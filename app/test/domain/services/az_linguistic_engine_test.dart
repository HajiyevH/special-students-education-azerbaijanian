import 'package:flutter_test/flutter_test.dart';
import 'package:aac_app/domain/entities/grammar_variation.dart';
import 'package:aac_app/domain/services/az_linguistic_engine.dart';
import 'package:aac_app/domain/services/az_word_reorder.dart';

void main() {
  late AzLinguisticEngine engine;

  setUp(() {
    engine = AzLinguisticEngine();
  });

  group('AzLinguisticEngine', () {
    test('empty tokens returns empty result', () {
      final result = engine.process([]);
      expect(result.displayText, '');
      expect(result.orderedTokens, isEmpty);
      expect(result.audioUris, isEmpty);
      expect(result.explanation, '');
    });

    test('single word returns that word', () {
      final result = engine.process([
        const WordToken(text: 'alma', role: GrammarRole.directObject),
      ]);
      expect(result.displayText, 'alma');
      expect(result.orderedTokens, hasLength(1));
      expect(result.explanation, '');
    });

    test('two words (noun + verb) reorders to noun then verb', () {
      final result = engine.process([
        const WordToken(text: 'istəyirəm', role: GrammarRole.verb),
        const WordToken(text: 'alma', role: GrammarRole.directObject),
      ]);
      expect(result.displayText, 'alma istəyirəm');
    });

    test('Subject + Object + Verb reorders correctly (SOV)', () {
      final result = engine.process([
        const WordToken(text: 'istəyirəm', role: GrammarRole.verb),
        const WordToken(text: 'Mən', role: GrammarRole.subject),
        const WordToken(text: 'su', role: GrammarRole.directObject),
      ]);
      expect(result.displayText, 'Mən su istəyirəm');
    });

    test('audio URIs collected in correct order', () {
      final result = engine.process([
        const WordToken(
          text: 'istəyirəm',
          role: GrammarRole.verb,
          audioUri: 'asset://audio/isteyirem.m4a',
        ),
        const WordToken(
          text: 'alma',
          role: GrammarRole.directObject,
          audioUri: 'asset://audio/alma.m4a',
        ),
      ]);
      // After SOV reorder: alma, istəyirəm
      expect(result.audioUris, [
        'asset://audio/alma.m4a',
        'asset://audio/isteyirem.m4a',
      ]);
    });

    test('null audio URIs skipped', () {
      final result = engine.process([
        const WordToken(text: 'alma', role: GrammarRole.directObject),
        const WordToken(
          text: 'istəyirəm',
          role: GrammarRole.verb,
          audioUri: 'asset://audio/isteyirem.m4a',
        ),
      ]);
      expect(result.audioUris, hasLength(1));
      expect(result.audioUris.first, 'asset://audio/isteyirem.m4a');
    });

    test('explanation mentions SOV reordering', () {
      final result = engine.process([
        const WordToken(text: 'istəyirəm', role: GrammarRole.verb),
        const WordToken(text: 'alma', role: GrammarRole.directObject),
      ]);
      expect(result.explanation, contains('SOV sıralaması tətbiq edildi'));
    });

    test('preview returns same text as full process', () {
      final tokens = [
        const WordToken(text: 'istəyirəm', role: GrammarRole.verb),
        const WordToken(text: 'alma', role: GrammarRole.directObject),
      ];
      final preview = engine.preview(tokens);
      final full = engine.process(tokens);
      expect(preview, full.displayText);
    });

    test('question word placement near verb', () {
      final result = engine.process([
        const WordToken(text: 'istəyirsən', role: GrammarRole.verb),
        const WordToken(text: 'nə', role: GrammarRole.question),
      ]);
      // question comes before verb
      expect(result.displayText, 'nə istəyirsən');
    });

    test('multiple objects maintain relative order', () {
      final result = engine.process([
        const WordToken(text: 'alma', role: GrammarRole.directObject),
        const WordToken(text: 'su', role: GrammarRole.directObject),
        const WordToken(text: 'ver', role: GrammarRole.verb),
      ]);
      expect(result.displayText, 'alma su ver');
    });

    test('all verbs case (verb still last)', () {
      final result = engine.process([
        const WordToken(text: 'gəl', role: GrammarRole.verb),
        const WordToken(text: 'otur', role: GrammarRole.verb),
      ]);
      // Both verbs, maintain original order at end
      expect(result.displayText, 'gəl otur');
    });

    test('no verb case (just objects)', () {
      final result = engine.process([
        const WordToken(text: 'alma', role: GrammarRole.directObject),
        const WordToken(text: 'su', role: GrammarRole.directObject),
      ]);
      expect(result.displayText, 'alma su');
    });

    test('modifier + noun + verb ordering', () {
      final result = engine.process([
        const WordToken(text: 'istəyirəm', role: GrammarRole.verb),
        const WordToken(
          text: 'böyük',
          role: GrammarRole.modifier,
          modifies: 'alma',
        ),
        const WordToken(text: 'alma', role: GrammarRole.directObject),
      ]);
      expect(result.displayText, 'böyük alma istəyirəm');
    });

    test('display text has spaces between words', () {
      final result = engine.process([
        const WordToken(text: 'Mən', role: GrammarRole.subject),
        const WordToken(text: 'alma', role: GrammarRole.directObject),
        const WordToken(text: 'istəyirəm', role: GrammarRole.verb),
      ]);
      expect(result.displayText, 'Mən alma istəyirəm');
      expect(result.displayText.contains('  '), isFalse);
    });

    test('SentenceResult equality and toString work', () {
      const a = SentenceResult(
        displayText: 'alma istəyirəm',
        orderedTokens: [],
        audioUris: [],
        explanation: 'test',
      );
      const b = SentenceResult(
        displayText: 'alma istəyirəm',
        orderedTokens: [],
        audioUris: [],
        explanation: 'test',
      );
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
      expect(a.toString(), contains('alma istəyirəm'));
    });
  });
}
