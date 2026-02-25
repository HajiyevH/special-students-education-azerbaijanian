import 'package:aac_app/domain/entities/card.dart';
import 'package:aac_app/domain/entities/grammar_variation.dart';
import 'package:aac_app/domain/services/az_word_reorder.dart';
import 'package:aac_app/ui/providers/sentence_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;

  final now = DateTime.now();

  AacCard createCard({
    required String id,
    required String labelAz,
    GrammarRole grammarRole = GrammarRole.directObject,
    String? audioUri,
  }) {
    return AacCard(
      id: id,
      categoryId: 'cat-1',
      labelAz: labelAz,
      isHidden: false,
      sortOrder: 0,
      grammarRole: grammarRole,
      audioUri: audioUri,
      createdAt: now,
      updatedAt: now,
    );
  }

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
  });

  group('SentenceNotifier', () {
    test('initial state is empty', () {
      final state = container.read(sentenceNotifierProvider);

      expect(state.rawTokens, isEmpty);
      expect(state.processedResult, isNull);
      expect(state.isProcessing, isFalse);
      expect(state.isEmpty, isTrue);
      expect(state.displayText, '');
    });

    test('addWord adds token and processes sentence', () {
      final notifier = container.read(sentenceNotifierProvider.notifier);
      notifier.addWord(createCard(id: '1', labelAz: 'alma'));

      final state = container.read(sentenceNotifierProvider);

      expect(state.rawTokens.length, 1);
      expect(state.rawTokens.first.text, 'alma');
      expect(state.rawTokens.first.role, GrammarRole.directObject);
      expect(state.processedResult, isNotNull);
      expect(state.displayText, 'alma');
      expect(state.isEmpty, isFalse);
    });

    test('addWord preserves grammar role from card', () {
      final notifier = container.read(sentenceNotifierProvider.notifier);
      notifier.addWord(createCard(
        id: '1',
        labelAz: 'istəyirəm',
        grammarRole: GrammarRole.verb,
      ));

      final state = container.read(sentenceNotifierProvider);

      expect(state.rawTokens.first.role, GrammarRole.verb);
    });

    test('addWord preserves audio URI from card', () {
      final notifier = container.read(sentenceNotifierProvider.notifier);
      notifier.addWord(createCard(
        id: '1',
        labelAz: 'alma',
        audioUri: 'asset://audio/food/alma.m4a',
      ));

      final state = container.read(sentenceNotifierProvider);

      expect(state.rawTokens.first.audioUri, 'asset://audio/food/alma.m4a');
    });

    test('addToken adds raw WordToken', () {
      final notifier = container.read(sentenceNotifierProvider.notifier);
      notifier.addToken(const WordToken(
        text: 'su',
        role: GrammarRole.directObject,
      ));

      final state = container.read(sentenceNotifierProvider);

      expect(state.rawTokens.length, 1);
      expect(state.rawTokens.first.text, 'su');
    });

    test('removeLastWord removes last token', () {
      final notifier = container.read(sentenceNotifierProvider.notifier);
      notifier.addWord(createCard(id: '1', labelAz: 'alma'));
      notifier.addWord(createCard(id: '2', labelAz: 'su'));
      notifier.removeLastWord();

      final state = container.read(sentenceNotifierProvider);

      expect(state.rawTokens.length, 1);
      expect(state.rawTokens.first.text, 'alma');
    });

    test('removeLastWord on empty state does nothing', () {
      final notifier = container.read(sentenceNotifierProvider.notifier);
      notifier.removeLastWord();

      final state = container.read(sentenceNotifierProvider);

      expect(state.rawTokens, isEmpty);
      expect(state.displayText, '');
    });

    test('clear resets state completely', () {
      final notifier = container.read(sentenceNotifierProvider.notifier);
      notifier.addWord(createCard(id: '1', labelAz: 'alma'));
      notifier.addWord(createCard(
        id: '2',
        labelAz: 'istəyirəm',
        grammarRole: GrammarRole.verb,
      ));
      notifier.clear();

      final state = container.read(sentenceNotifierProvider);

      expect(state.rawTokens, isEmpty);
      expect(state.processedResult, isNull);
      expect(state.isEmpty, isTrue);
      expect(state.displayText, '');
    });

    test('SOV reordering happens automatically', () {
      final notifier = container.read(sentenceNotifierProvider.notifier);
      // Add verb first (wrong order), then object
      notifier.addWord(createCard(
        id: '1',
        labelAz: 'istəyirəm',
        grammarRole: GrammarRole.verb,
      ));
      notifier.addWord(createCard(id: '2', labelAz: 'alma'));

      final state = container.read(sentenceNotifierProvider);

      // SOV reordering: object before verb
      expect(state.displayText, 'alma istəyirəm');
    });

    test('getAudioSequence returns correct URIs in SOV order', () {
      final notifier = container.read(sentenceNotifierProvider.notifier);
      notifier.addWord(createCard(
        id: '1',
        labelAz: 'istəyirəm',
        grammarRole: GrammarRole.verb,
        audioUri: 'asset://audio/actions/isteyirem.m4a',
      ));
      notifier.addWord(createCard(
        id: '2',
        labelAz: 'alma',
        audioUri: 'asset://audio/food/alma.m4a',
      ));

      final uris = notifier.getAudioSequence();

      // SOV order: object audio first, verb audio last
      expect(uris, [
        'asset://audio/food/alma.m4a',
        'asset://audio/actions/isteyirem.m4a',
      ]);
    });

    test('multiple words build correct sentence with S-O-V order', () {
      final notifier = container.read(sentenceNotifierProvider.notifier);
      notifier.addWord(createCard(
        id: '1',
        labelAz: 'Mən',
        grammarRole: GrammarRole.subject,
      ));
      notifier.addWord(createCard(id: '2', labelAz: 'alma'));
      notifier.addWord(createCard(
        id: '3',
        labelAz: 'istəyirəm',
        grammarRole: GrammarRole.verb,
      ));

      final state = container.read(sentenceNotifierProvider);

      expect(state.displayText, 'Mən alma istəyirəm');
      expect(state.rawTokens.length, 3);
    });

    test('SentenceState.copyWith works correctly', () {
      const state = SentenceState();
      final updated = state.copyWith(
        isProcessing: true,
        rawTokens: [
          const WordToken(text: 'test', role: GrammarRole.directObject),
        ],
      );

      expect(updated.isProcessing, isTrue);
      expect(updated.rawTokens.length, 1);
      expect(updated.processedResult, isNull);
    });

    test('getAudioSequence skips cards without audio', () {
      final notifier = container.read(sentenceNotifierProvider.notifier);
      notifier.addWord(createCard(
        id: '1',
        labelAz: 'alma',
        audioUri: 'asset://audio/food/alma.m4a',
      ));
      notifier.addWord(createCard(id: '2', labelAz: 'su'));

      final uris = notifier.getAudioSequence();

      expect(uris.length, 1);
      expect(uris.first, 'asset://audio/food/alma.m4a');
    });
  });
}
