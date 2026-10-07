import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/card.dart';
import '../../domain/entities/word_type.dart';
import '../../domain/services/az_linguistic_engine.dart';
import '../../domain/services/az_word_reorder.dart';
import '../../domain/services/sentence_builder.dart';
import '../../domain/services/az_verb_morphology.dart';
import '../../domain/services/az_suffix_engine.dart';
import '../../domain/services/az_word_forms.dart';
import '../../domain/services/az_noun_morphology.dart';
import '../../domain/entities/grammar_variation.dart';

part 'sentence_provider.g.dart';

/// State class for sentence building
class SentenceState {
  final List<WordToken> rawTokens;
  final SentenceResult? processedResult;
  final bool isProcessing;

  const SentenceState({
    this.rawTokens = const [],
    this.processedResult,
    this.isProcessing = false,
  });

  SentenceState copyWith({
    List<WordToken>? rawTokens,
    SentenceResult? processedResult,
    bool? isProcessing,
  }) {
    return SentenceState(
      rawTokens: rawTokens ?? this.rawTokens,
      processedResult: processedResult ?? this.processedResult,
      isProcessing: isProcessing ?? this.isProcessing,
    );
  }

  /// Convenience getter for the display text
  String get displayText => processedResult?.displayText ?? '';

  /// Convenience getter for whether the sentence is empty
  bool get isEmpty => rawTokens.isEmpty;
}

/// Notifier that manages sentence building state
@riverpod
class SentenceNotifier extends _$SentenceNotifier {
  late SentenceBuilder _builder;

  @override
  SentenceState build() {
    _builder = SentenceBuilder();
    return const SentenceState();
  }

  /// Add a word from an AacCard to the sentence
  WordToken addWord(AacCard card) {
    final token = _tokenForCard(card);
    _builder.addWord(token);
    _updateState();
    return token;
  }

  String previewCard(AacCard card) => AzLinguisticEngine()
      .previewWord(_builder.rawTokens, _tokenForCard(card))
      .text;

  WordToken _tokenForCard(AacCard card) => WordToken(
    text: card.labelAz,
    role: card.grammarRole,
    audioUri: card.audioUri,
    adjectiveRoot: card.wordType == WordType.adjective
        ? (card.rootForm ?? card.labelAz)
        : null,
    verbRoot: card.wordType == WordType.verb
        ? AzVerbMorphology().resolveRoot(card.labelAz, card.rootForm)
        : null,
    nounRoot: card.wordType == WordType.noun
        ? AzNounMorphology().root(card.labelAz, card.rootForm)
        : null,
    subjectPerson:
        card.wordType == WordType.noun &&
            card.grammarRole == GrammarRole.subject
        ? (card.labelAz.endsWith('lar') || card.labelAz.endsWith('lər')
              ? PersonType.onlar
              : PersonType.o)
        : null,
  );

  void setFormAudio(WordToken token, Map<String, String> audio) {
    _builder.setFormAudio(token, audio);
    _updateState();
  }

  /// Explicitly selected tense/case forms are not automatically re-inflected.
  void addVariation(AacCard card, GrammarVariation form) {
    final role = AzWordForms().roleFor(
      form,
      card.grammarRole,
      card.wordType.name,
    );
    addToken(
      WordToken(
        text: form.form,
        role: role,
        audioUri: form.audioUri,
        requiresExactAudio: true,
        verbCaseRoot: card.wordType == WordType.verb && role == GrammarRole.verb
            ? AzVerbMorphology().resolveRoot(card.labelAz, card.rootForm)
            : null,
        subjectPerson:
            role == GrammarRole.subject && card.wordType == WordType.noun
            ? (form.type == GrammarType.plural
                  ? PersonType.onlar
                  : PersonType.o)
            : null,
      ),
    );
  }

  /// Add a raw WordToken to the sentence
  void addToken(WordToken token) {
    _builder.addWord(token);
    _updateState();
  }

  /// Remove the last word from the sentence
  void removeLastWord() {
    _builder.removeLastWord();
    _updateState();
  }

  /// Clear all words from the sentence
  void clear() {
    _builder.clear();
    state = const SentenceState();
  }

  /// Get audio URIs in correct playback order
  List<String> getAudioSequence() {
    return _builder.getAudioSequence();
  }

  void _updateState() {
    final result = _builder.build();
    state = SentenceState(
      rawTokens: _builder.rawTokens,
      processedResult: result,
    );
  }
}
