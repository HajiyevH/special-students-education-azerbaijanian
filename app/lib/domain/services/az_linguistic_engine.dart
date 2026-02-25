import 'az_vowel_harmony.dart';
import 'az_word_reorder.dart';
import '../entities/grammar_variation.dart';

/// Result of processing a list of word tokens through the linguistic engine
class SentenceResult {
  /// The full grammatically correct Azerbaijani sentence
  final String displayText;

  /// Tokens in their correct SOV order (with suffixes applied to display text)
  final List<WordToken> orderedTokens;

  /// Audio URIs in the correct playback order
  final List<String> audioUris;

  /// Brief explanation of transformations applied
  /// e.g., "məktəbə: dative case of məktəb; gedirəm: 1st person present of getmək"
  final String explanation;

  const SentenceResult({
    required this.displayText,
    required this.orderedTokens,
    required this.audioUris,
    this.explanation = '',
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SentenceResult &&
          runtimeType == other.runtimeType &&
          displayText == other.displayText &&
          audioUris.length == other.audioUris.length &&
          orderedTokens.length == other.orderedTokens.length &&
          explanation == other.explanation;

  @override
  int get hashCode =>
      Object.hash(displayText, orderedTokens.length, audioUris.length, explanation);

  @override
  String toString() =>
      'SentenceResult(displayText: $displayText, tokens: ${orderedTokens.length}, audio: ${audioUris.length})';
}

/// Main orchestrator for Azerbaijani sentence construction.
/// Takes raw tapped words and produces grammatically correct output.
class AzLinguisticEngine {
  final AzWordReorder _reorder = AzWordReorder();
  // ignore: unused_field – will be used when suffix engine is added
  final AzVowelHarmony _harmony = AzVowelHarmony();

  /// Process a list of word tokens into a grammatically correct sentence.
  ///
  /// Steps:
  /// 1. Reorder tokens into SOV order
  /// 2. Apply suffixes based on grammatical context (future enhancement)
  /// 3. Build display text and audio sequence
  SentenceResult process(List<WordToken> tokens) {
    if (tokens.isEmpty) {
      return const SentenceResult(
        displayText: '',
        orderedTokens: [],
        audioUris: [],
      );
    }

    // Step 1: Reorder into SOV
    final ordered = _reorder.reorder(tokens);

    // Step 2: Build display text
    final displayText = ordered.map((t) => t.text).join(' ');

    // Step 3: Collect audio URIs in order, skip nulls
    final audioUris = ordered
        .where((t) => t.audioUri != null)
        .map((t) => t.audioUri!)
        .toList();

    // Step 4: Build explanation
    final explanation = _buildExplanation(tokens, ordered);

    return SentenceResult(
      displayText: displayText,
      orderedTokens: ordered,
      audioUris: audioUris,
      explanation: explanation,
    );
  }

  /// Preview: show what the sentence would look like without full processing.
  String preview(List<WordToken> tokens) {
    if (tokens.isEmpty) return '';
    final ordered = _reorder.reorder(tokens);
    return ordered.map((t) => t.text).join(' ');
  }

  String _buildExplanation(
    List<WordToken> original,
    List<WordToken> reordered,
  ) {
    if (original.length <= 1) return '';

    final parts = <String>[];

    // Check if reordering happened
    if (!_sameOrder(original, reordered)) {
      parts.add('SOV sıralaması tətbiq edildi');
    }

    // Describe roles
    for (final token in reordered) {
      switch (token.role) {
        case GrammarRole.subject:
          parts.add('${token.text}: mübtəda');
        case GrammarRole.verb:
          parts.add('${token.text}: xəbər (sonda)');
        case GrammarRole.directObject:
          parts.add('${token.text}: tamamlıq');
        default:
          break;
      }
    }

    return parts.join('; ');
  }

  bool _sameOrder(List<WordToken> a, List<WordToken> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].text != b[i].text) return false;
    }
    return true;
  }
}
