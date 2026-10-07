import 'az_linguistic_engine.dart';
import 'az_word_reorder.dart';
import '../entities/grammar_variation.dart';

/// Manages the list of word tokens for sentence building.
/// Acts as the bridge between UI taps and the linguistic engine.
class SentenceBuilder {
  final AzLinguisticEngine _engine = AzLinguisticEngine();
  final List<WordToken> _tokens = [];

  /// Get current raw tokens (in tap order)
  List<WordToken> get rawTokens => List.unmodifiable(_tokens);

  /// Get the number of tokens
  int get length => _tokens.length;

  /// Check if empty
  bool get isEmpty => _tokens.isEmpty;

  /// Add a word token
  void addWord(WordToken token) {
    _tokens.add(token);
  }

  void setFormAudio(WordToken token, Map<String, String> audio) {
    final index = _tokens.indexWhere((t) => identical(t, token));
    if (index < 0) return; // The sentence may have been cleared during loading.
    _tokens[index] = WordToken(
      text: token.text,
      role: token.role,
      audioUri: token.audioUri,
      modifies: token.modifies,
      adjectiveRoot: token.adjectiveRoot,
      verbRoot: token.verbRoot,
      verbCaseRoot: token.verbCaseRoot,
      nounRoot: token.nounRoot,
      subjectPerson: token.subjectPerson,
      requiresExactAudio: token.requiresExactAudio,
      formAudioUris: Map.unmodifiable(audio),
    );
  }

  /// Add a word from simple parameters
  void addWordFromParams({
    required String text,
    required GrammarRole role,
    String? audioUri,
  }) {
    _tokens.add(WordToken(text: text, role: role, audioUri: audioUri));
  }

  /// Remove the last added word
  void removeLastWord() {
    if (_tokens.isNotEmpty) {
      _tokens.removeLast();
    }
  }

  /// Clear all tokens
  void clear() {
    _tokens.clear();
  }

  /// Process tokens through the linguistic engine.
  /// Returns the grammatically correct sentence.
  SentenceResult build() {
    return _engine.process(_tokens);
  }

  /// Get a preview of the sentence (quick, no heavy processing)
  String preview() {
    return _engine.preview(_tokens);
  }

  /// Get audio URIs in correct playback order
  List<String> getAudioSequence() {
    return build().audioUris;
  }

  /// Get the display text of the processed sentence
  String getDisplayText() {
    return build().displayText;
  }
}
