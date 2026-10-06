import 'package:flutter_test/flutter_test.dart';
import 'package:aac_app/domain/services/az_word_reorder.dart';

void main() {
  late AzWordReorder reorder;

  setUp(() {
    reorder = AzWordReorder();
  });

  List<String> texts(List<WordToken> tokens) =>
      tokens.map((t) => t.text).toList();

  group('AzWordReorder', () {
    test(
      'unbound adjective tapped from the board precedes the direct noun',
      () {
        final input = [
          const WordToken(text: 'İstəyirəm', role: GrammarRole.verb),
          const WordToken(text: 'Mənə', role: GrammarRole.indirectObject),
          const WordToken(text: 'Alma', role: GrammarRole.directObject),
          const WordToken(text: 'Böyük', role: GrammarRole.modifier),
        ];
        expect(texts(reorder.reorder(input)), [
          'Mənə',
          'Böyük',
          'Alma',
          'İstəyirəm',
        ]);
      },
    );
    test('empty list returns empty list', () {
      expect(reorder.reorder([]), isEmpty);
    });

    test('single word returns unchanged', () {
      final input = [
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
      ];
      expect(texts(reorder.reorder(input)), ['Alma']);
    });

    test('single verb returns unchanged', () {
      final input = [
        const WordToken(text: 'İstəyirəm', role: GrammarRole.verb),
      ];
      expect(texts(reorder.reorder(input)), ['İstəyirəm']);
    });

    test('basic SOV: subject + direct object + verb', () {
      final input = [
        const WordToken(text: 'Gedirəm', role: GrammarRole.verb),
        const WordToken(text: 'Mən', role: GrammarRole.subject),
        const WordToken(text: 'Məktəb', role: GrammarRole.directObject),
      ];
      expect(texts(reorder.reorder(input)), ['Mən', 'Məktəb', 'Gedirəm']);
    });

    test('subject moves to front', () {
      final input = [
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
        const WordToken(text: 'Sən', role: GrammarRole.subject),
        const WordToken(text: 'Yemək', role: GrammarRole.verb),
      ];
      expect(texts(reorder.reorder(input)), ['Sən', 'Alma', 'Yemək']);
    });

    test('verb moves to end', () {
      final input = [
        const WordToken(text: 'İstəyirəm', role: GrammarRole.verb),
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
      ];
      expect(texts(reorder.reorder(input)), ['Alma', 'İstəyirəm']);
    });

    test('indirect object before direct object', () {
      final input = [
        const WordToken(text: 'Sən', role: GrammarRole.subject),
        const WordToken(text: 'Baxmaq', role: GrammarRole.verb),
        const WordToken(text: 'Mən', role: GrammarRole.indirectObject),
      ];
      expect(texts(reorder.reorder(input)), ['Sən', 'Mən', 'Baxmaq']);
    });

    test('question word moves near verb', () {
      final input = [
        const WordToken(text: 'Nə', role: GrammarRole.question),
        const WordToken(text: 'Sən', role: GrammarRole.subject),
        const WordToken(text: 'Yemək', role: GrammarRole.verb),
      ];
      expect(texts(reorder.reorder(input)), ['Sən', 'Nə', 'Yemək']);
    });

    test('modifier stays before its noun', () {
      final input = [
        const WordToken(
          text: 'Böyük',
          role: GrammarRole.modifier,
          modifies: 'Alma',
        ),
        const WordToken(text: 'İstəyirəm', role: GrammarRole.verb),
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
      ];
      expect(texts(reorder.reorder(input)), ['Böyük', 'Alma', 'İstəyirəm']);
    });

    test('adverb placed after subject before objects', () {
      final input = [
        const WordToken(text: 'Sabah', role: GrammarRole.adverb),
        const WordToken(text: 'Mən', role: GrammarRole.subject),
        const WordToken(text: 'Getmək', role: GrammarRole.verb),
        const WordToken(text: 'Məktəb', role: GrammarRole.directObject),
      ];
      expect(texts(reorder.reorder(input)), [
        'Mən',
        'Sabah',
        'Məktəb',
        'Getmək',
      ]);
    });

    test('multiple modifiers with different nouns', () {
      final input = [
        const WordToken(
          text: 'Böyük',
          role: GrammarRole.modifier,
          modifies: 'Alma',
        ),
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
        const WordToken(
          text: 'Kiçik',
          role: GrammarRole.modifier,
          modifies: 'Ev',
        ),
        const WordToken(text: 'Ev', role: GrammarRole.directObject),
      ];
      expect(texts(reorder.reorder(input)), ['Böyük', 'Alma', 'Kiçik', 'Ev']);
    });

    test('negation placed just before verb', () {
      final input = [
        const WordToken(text: 'Mən', role: GrammarRole.subject),
        const WordToken(text: 'Deyil', role: GrammarRole.negation),
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
        const WordToken(text: 'İstəyirəm', role: GrammarRole.verb),
      ];
      expect(texts(reorder.reorder(input)), [
        'Mən',
        'Alma',
        'Deyil',
        'İstəyirəm',
      ]);
    });

    test('no verb present orders other elements normally', () {
      final input = [
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
        const WordToken(text: 'Mən', role: GrammarRole.subject),
      ];
      expect(texts(reorder.reorder(input)), ['Mən', 'Alma']);
    });

    test('all verbs keeps them at end in original order', () {
      final input = [
        const WordToken(text: 'Yemək', role: GrammarRole.verb),
        const WordToken(text: 'İçmək', role: GrammarRole.verb),
        const WordToken(text: 'Getmək', role: GrammarRole.verb),
      ];
      expect(texts(reorder.reorder(input)), ['Yemək', 'İçmək', 'Getmək']);
    });

    test('multiple objects with indirect before direct', () {
      final input = [
        const WordToken(text: 'Mən', role: GrammarRole.subject),
        const WordToken(text: 'Kitab', role: GrammarRole.directObject),
        const WordToken(text: 'Vermək', role: GrammarRole.verb),
        const WordToken(text: 'Sənə', role: GrammarRole.indirectObject),
      ];
      expect(texts(reorder.reorder(input)), ['Mən', 'Sənə', 'Kitab', 'Vermək']);
    });

    test('full sentence: subject + adverb + indirect + direct + verb', () {
      final input = [
        const WordToken(text: 'Vermək', role: GrammarRole.verb),
        const WordToken(text: 'Kitab', role: GrammarRole.directObject),
        const WordToken(text: 'Sabah', role: GrammarRole.adverb),
        const WordToken(text: 'Sənə', role: GrammarRole.indirectObject),
        const WordToken(text: 'Mən', role: GrammarRole.subject),
      ];
      expect(texts(reorder.reorder(input)), [
        'Mən',
        'Sabah',
        'Sənə',
        'Kitab',
        'Vermək',
      ]);
    });

    test('question with indirect object', () {
      final input = [
        const WordToken(text: 'Kim', role: GrammarRole.question),
        const WordToken(text: 'Sənə', role: GrammarRole.indirectObject),
        const WordToken(text: 'Vermək', role: GrammarRole.verb),
      ];
      expect(texts(reorder.reorder(input)), ['Sənə', 'Kim', 'Vermək']);
    });

    test('modifier without modifies target goes after objects', () {
      final input = [
        const WordToken(text: 'Yaxşı', role: GrammarRole.modifier),
        const WordToken(text: 'Mən', role: GrammarRole.subject),
        const WordToken(text: 'Etmək', role: GrammarRole.verb),
      ];
      expect(texts(reorder.reorder(input)), ['Mən', 'Yaxşı', 'Etmək']);
    });

    test('preserves audioUri and modifies through reorder', () {
      final input = [
        const WordToken(
          text: 'İstəyirəm',
          role: GrammarRole.verb,
          audioUri: 'asset://audio/verb.m4a',
        ),
        const WordToken(
          text: 'Alma',
          role: GrammarRole.directObject,
          audioUri: 'asset://audio/alma.m4a',
        ),
      ];
      final result = reorder.reorder(input);
      expect(result[0].text, 'Alma');
      expect(result[0].audioUri, 'asset://audio/alma.m4a');
      expect(result[1].text, 'İstəyirəm');
      expect(result[1].audioUri, 'asset://audio/verb.m4a');
    });

    test('negation + question: question before negation before verb', () {
      final input = [
        const WordToken(text: 'Mən', role: GrammarRole.subject),
        const WordToken(text: 'Niyə', role: GrammarRole.question),
        const WordToken(text: 'Yox', role: GrammarRole.negation),
        const WordToken(text: 'Getmək', role: GrammarRole.verb),
      ];
      expect(texts(reorder.reorder(input)), ['Mən', 'Niyə', 'Yox', 'Getmək']);
    });
  });
}
