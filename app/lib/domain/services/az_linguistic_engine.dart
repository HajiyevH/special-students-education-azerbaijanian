import 'az_predicate_agreement.dart';
import 'az_word_reorder.dart';
import 'az_verb_morphology.dart';
import 'az_suffix_engine.dart';
import 'az_verb_government.dart';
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
  int get hashCode => Object.hash(
    displayText,
    orderedTokens.length,
    audioUris.length,
    explanation,
  );

  @override
  String toString() =>
      'SentenceResult(displayText: $displayText, tokens: ${orderedTokens.length}, audio: ${audioUris.length})';
}

/// Main orchestrator for Azerbaijani sentence construction.
/// Takes raw tapped words and produces grammatically correct output.
class AzLinguisticEngine {
  final AzWordReorder _reorder = AzWordReorder();
  final _agreement = AzPredicateAgreement();
  final _verbs = AzVerbMorphology();

  /// Process a list of word tokens into a grammatically correct sentence.
  ///
  /// Steps:
  /// 1. Apply present verb and adjective agreement in supported clauses
  /// 2. Reorder tokens into SOV order
  /// 3. Build display text and audio sequence
  SentenceResult process(List<WordToken> tokens) {
    if (tokens.isEmpty) {
      return const SentenceResult(
        displayText: '',
        orderedTokens: [],
        audioUris: [],
      );
    }

    // Step 1: Apply agreement and reorder into SOV
    final ordered = _reorder.reorder(_inflect(tokens));

    // Step 2: Build display text
    final displayText = ordered.map((t) => t.text).join(' ');

    // Step 3: Collect audio URIs in order, skip nulls
    final audioUris = ordered
        .where((t) => t.audioUri != null && t.audioUri!.trim().isNotEmpty)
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
    return process(tokens).displayText;
  }

  /// Preview the candidate's form without reordering or changing raw words.
  WordToken previewWord(List<WordToken> tokens, WordToken candidate) =>
      _inflect([...tokens, candidate]).last;

  List<WordToken> _inflect(List<WordToken> tokens) =>
      _agreeVerbs(_agreePredicate(AzVerbGovernment().apply(tokens)));

  List<WordToken> _agreePredicate(List<WordToken> tokens) {
    final subjects = tokens
        .where((t) => t.role == GrammarRole.subject)
        .toList();
    final adjectives = tokens
        .where(
          (t) =>
              t.adjectiveRoot != null &&
              t.role == GrammarRole.modifier &&
              t.modifies == null,
        )
        .toList();
    // One-clause present statements only. A noun or verb makes the adjective
    // a modifier; ambiguous/multiple subjects or predicates stay untouched.
    if (subjects.length != 1 ||
        adjectives.length != 1 ||
        tokens.any(
          (t) =>
              t.role != GrammarRole.subject &&
              t.role != GrammarRole.modifier &&
              t.role != GrammarRole.adverb,
        ) ||
        tokens.where((t) => t.role == GrammarRole.modifier).length != 1)
      return tokens;
    final adjective = adjectives.single;
    final person = _subjectPerson(subjects.single);
    if (person == null) return tokens;
    final form = _agreement.agree(
      adjective.adjectiveRoot!,
      AzPredicateAgreement.pronouns[person.index],
    );
    if (form == null) return tokens;
    return tokens
        .map(
          (t) => identical(t, adjective)
              ? WordToken(
                  text: form,
                  role: GrammarRole.verb,
                  audioUri: adjective.formAudioUris[form],
                  adjectiveRoot: adjective.adjectiveRoot,
                  formAudioUris: adjective.formAudioUris,
                  requiresExactAudio: true,
                )
              : t,
        )
        .toList();
  }

  List<WordToken> _agreeVerbs(List<WordToken> tokens) {
    final subjects = tokens
        .where((t) => t.role == GrammarRole.subject)
        .toList();
    final verbs = tokens.where((t) => t.role == GrammarRole.verb).toList();
    if (subjects.length != 1 ||
        verbs.length != 1 ||
        verbs.single.verbRoot == null ||
        tokens.any((t) => t.role == GrammarRole.negation))
      return tokens;
    final person = _subjectPerson(subjects.single);
    if (person == null) return tokens;
    final verb = verbs.single;
    final form = _verbs.conjugate(verb.verbRoot!, AzTense.present, person);
    final sameWord = AzPredicateAgreement.lower(verb.text) == form;
    return tokens
        .map(
          (t) => identical(t, verb)
              ? WordToken(
                  text: form,
                  role: GrammarRole.verb,
                  verbRoot: verb.verbRoot,
                  verbCaseRoot: verb.verbCaseRoot,
                  audioUri:
                      verb.formAudioUris[form] ??
                      (sameWord ? verb.audioUri : null),
                  formAudioUris: verb.formAudioUris,
                  requiresExactAudio: true,
                )
              : t,
        )
        .toList();
  }

  PersonType? _subjectPerson(WordToken subject) {
    final index = AzPredicateAgreement.pronouns.indexOf(
      AzPredicateAgreement.lower(subject.text),
    );
    return index >= 0 ? PersonType.values[index] : subject.subjectPerson;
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
