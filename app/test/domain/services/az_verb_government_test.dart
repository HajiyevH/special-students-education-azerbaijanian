import 'package:aac_app/domain/entities/card.dart';
import 'package:aac_app/domain/entities/grammar_variation.dart';
import 'package:aac_app/domain/entities/word_type.dart';
import 'package:aac_app/domain/services/az_linguistic_engine.dart';
import 'package:aac_app/domain/services/az_word_reorder.dart';
import 'package:aac_app/domain/services/sentence_builder.dart';
import 'package:aac_app/ui/providers/sentence_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final engine = AzLinguisticEngine();
  const me = WordToken(text: 'Mən', role: GrammarRole.subject);
  const go = WordToken(text: 'Get', role: GrammarRole.verb, verbRoot: 'getmək');
  WordToken place(String root) => WordToken(
    text: root,
    role: GrammarRole.directObject,
    nounRoot: root,
    audioUri: 'bare.wav',
  );
  for (final entry in {
    'ev': 'evə',
    'məktəb': 'məktəbə',
    'tualet': 'tualetə',
    'mətbəx': 'mətbəxə',
    'yataq otağı': 'yataq otağına',
    'oyun meydançası': 'oyun meydançasına',
    'mağaza': 'mağazaya',
    'park': 'parka',
  }.entries) {
    test(
      '${entry.key} becomes an Azerbaijani destination in either tap order',
      () {
        for (final tokens in [
          [me, place(entry.key), go],
          [go, place(entry.key), me],
        ]) {
          final result = engine.process(tokens);
          expect(result.displayText, 'Mən ${entry.value} gedirəm');
          final noun = result.orderedTokens[1];
          expect(noun.role, GrammarRole.indirectObject);
          expect(noun.requiresExactAudio, true);
          expect(noun.audioUri, isNull);
        }
      },
    );
  }
  test('commands, coming and explicit tenses share destination government', () {
    expect(engine.process([place('ev'), go]).displayText, 'evə Get');
    const come = WordToken(
      text: 'Gəl',
      role: GrammarRole.verb,
      verbRoot: 'gəlmək',
    );
    expect(
      engine.process([me, place('ev'), come]).displayText,
      'Mən evə gəlirəm',
    );
    const past = WordToken(
      text: 'getdim',
      role: GrammarRole.verb,
      verbCaseRoot: 'getmək',
    );
    expect(
      engine.process([me, place('ev'), past]).displayText,
      'Mən evə getdim',
    );
  });
  test(
    'requests, explicit cases, unknown nouns and ambiguous complements stay unchanged',
    () {
      const want = WordToken(
        text: 'İstəyirəm',
        role: GrammarRole.verb,
        verbRoot: 'istəmək',
      );
      expect(
        engine.process([me, place('ev'), want]).displayText,
        'Mən ev istəyirəm',
      );
      expect(
        engine.process([me, place('alma'), go]).displayText,
        'Mən alma gedirəm',
      );
      const source = WordToken(
        text: 'evdən',
        role: GrammarRole.adverb,
        requiresExactAudio: true,
      );
      expect(engine.process([me, source, go]).displayText, 'Mən evdən gedirəm');
      expect(
        engine.process([me, place('ev'), place('məktəb'), go]).displayText,
        'Mən ev məktəb gedirəm',
      );
      expect(
        engine
            .process([me, place('ev'), go, want])
            .orderedTokens
            .any((t) => t.text == 'evə'),
        false,
      );
    },
  );
  test(
    'matching audio arrives without changing raw words; undo restores bare word',
    () {
      final builder = SentenceBuilder();
      final home = place('ev');
      builder.addWord(me);
      builder.addWord(home);
      builder.addWord(go);
      builder.setFormAudio(home, {'evə': 'destination.wav'});
      expect(builder.build().orderedTokens[1].audioUri, 'destination.wav');
      expect(builder.rawTokens[1].text, 'ev');
      builder.removeLastWord();
      expect(builder.build().displayText, 'Mən ev');
      expect(builder.build().orderedTokens[1].audioUri, 'bare.wav');
    },
  );
  test('real card metadata and selected past tense reach the engine', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final now = DateTime(2026);
    AacCard card(String id, String text, WordType type, GrammarRole role) =>
        AacCard(
          id: id,
          labelAz: text,
          wordType: type,
          grammarRole: role,
          isHidden: false,
          sortOrder: 0,
          createdAt: now,
          updatedAt: now,
        );
    final notifier = container.read(sentenceNotifierProvider.notifier);
    notifier.addWord(card('me', 'Mən', WordType.pronoun, GrammarRole.subject));
    final home = notifier.addWord(
      card('home', 'Ev', WordType.noun, GrammarRole.directObject),
    );
    final action = card('go', 'Get', WordType.verb, GrammarRole.verb);
    notifier.addWord(action);
    expect(
      container.read(sentenceNotifierProvider).displayText,
      'Mən evə gedirəm',
    );
    notifier.setFormAudio(home, {'evə': 'home-dative.wav'});
    expect(
      container
          .read(sentenceNotifierProvider)
          .processedResult!
          .orderedTokens[1]
          .audioUri,
      'home-dative.wav',
    );
    notifier.removeLastWord();
    notifier.addVariation(
      action,
      const GrammarVariation(
        id: 'past',
        wordId: 'go',
        form: 'getdim',
        label: 'Mən / keçmiş',
        type: GrammarType.tense,
        sortOrder: 0,
      ),
    );
    expect(
      container.read(sentenceNotifierProvider).displayText,
      'Mən evə getdim',
    );
  });
}
