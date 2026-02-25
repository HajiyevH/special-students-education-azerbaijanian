import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/card.dart';
import '../../domain/entities/grammar_variation.dart';
import '../../domain/services/az_linguistic_engine.dart';
import '../../domain/services/az_word_reorder.dart';
import '../../domain/services/sentence_builder.dart';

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
  void addWord(AacCard card) {
    final token = WordToken(
      text: card.labelAz,
      role: card.grammarRole,
      audioUri: card.audioUri,
    );
    _builder.addWord(token);
    _updateState();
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
