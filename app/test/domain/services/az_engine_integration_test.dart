import 'package:flutter_test/flutter_test.dart';
import 'package:aac_app/domain/entities/grammar_variation.dart';
import 'package:aac_app/domain/services/az_linguistic_engine.dart';
import 'package:aac_app/domain/services/az_word_reorder.dart';
import 'package:aac_app/domain/services/sentence_builder.dart';

void main() {
  late AzLinguisticEngine engine;
  late SentenceBuilder builder;

  setUp(() {
    engine = AzLinguisticEngine();
    builder = SentenceBuilder();
  });

  group('Basic sentence building (full pipeline)', () {
    test('1. [İstəyirəm] [Alma] → "Alma istəyirəm" (Object Verb)', () {
      final tokens = [
        const WordToken(text: 'İstəyirəm', role: GrammarRole.verb),
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
      ];
      final result = engine.process(tokens);
      expect(result.displayText, 'Alma İstəyirəm');
    });

    test('2. [Mən] [İstəyirəm] [Alma] → "Mən Alma istəyirəm" (S-O-V)', () {
      final tokens = [
        const WordToken(text: 'Mən', role: GrammarRole.subject),
        const WordToken(text: 'İstəyirəm', role: GrammarRole.verb),
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
      ];
      final result = engine.process(tokens);
      expect(result.displayText, 'Mən Alma İstəyirəm');
    });

    test('3. [Gedirəm] [Mən] [Məktəb] → "Mən Məktəb Gedirəm" (reordered)',
        () {
      final tokens = [
        const WordToken(text: 'Gedirəm', role: GrammarRole.verb),
        const WordToken(text: 'Mən', role: GrammarRole.subject),
        const WordToken(text: 'Məktəb', role: GrammarRole.directObject),
      ];
      final result = engine.process(tokens);
      expect(result.displayText, 'Mən Məktəb Gedirəm');
    });

    test('4. [Sən] [Baxmaq] [Mənə] → "Sən Mənə Baxmaq" (S-IO-V reorder)',
        () {
      final tokens = [
        const WordToken(text: 'Sən', role: GrammarRole.subject),
        const WordToken(text: 'Baxmaq', role: GrammarRole.verb),
        const WordToken(text: 'Mənə', role: GrammarRole.indirectObject),
      ];
      final result = engine.process(tokens);
      expect(result.displayText, 'Sən Mənə Baxmaq');
    });
  });

  group('Single word', () {
    test('5. Just [Alma] → "Alma"', () {
      final result = engine.process([
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
      ]);
      expect(result.displayText, 'Alma');
      expect(result.orderedTokens, hasLength(1));
    });

    test('6. Just [İstəyirəm] → "İstəyirəm"', () {
      final result = engine.process([
        const WordToken(text: 'İstəyirəm', role: GrammarRole.verb),
      ]);
      expect(result.displayText, 'İstəyirəm');
      expect(result.orderedTokens, hasLength(1));
    });
  });

  group('Edge cases', () {
    test('7. Empty input → empty result', () {
      final result = engine.process([]);
      expect(result.displayText, '');
      expect(result.orderedTokens, isEmpty);
      expect(result.audioUris, isEmpty);
      expect(result.explanation, '');
    });

    test('8. All nouns, no verb → just nouns in order', () {
      final tokens = [
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
        const WordToken(text: 'Su', role: GrammarRole.directObject),
        const WordToken(text: 'Çörək', role: GrammarRole.directObject),
      ];
      final result = engine.process(tokens);
      expect(result.displayText, 'Alma Su Çörək');
      expect(result.orderedTokens, hasLength(3));
      // Verify no verb in output
      expect(
        result.orderedTokens.where((t) => t.role == GrammarRole.verb),
        isEmpty,
      );
    });

    test('9. All verbs → all kept, maintain original order', () {
      final tokens = [
        const WordToken(text: 'Gedirəm', role: GrammarRole.verb),
        const WordToken(text: 'İstəyirəm', role: GrammarRole.verb),
        const WordToken(text: 'Baxıram', role: GrammarRole.verb),
      ];
      final result = engine.process(tokens);
      // All verbs go to the verb bucket and maintain original order
      expect(result.displayText, 'Gedirəm İstəyirəm Baxıram');
      expect(result.orderedTokens, hasLength(3));
    });

    test('10. Duplicate words → both kept', () {
      final tokens = [
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
      ];
      final result = engine.process(tokens);
      expect(result.displayText, 'Alma Alma');
      expect(result.orderedTokens, hasLength(2));
    });
  });

  group('Audio sequence', () {
    test('11. Words with audio URIs → collected in SOV order', () {
      final tokens = [
        const WordToken(
          text: 'İstəyirəm',
          role: GrammarRole.verb,
          audioUri: 'asset://audio/isteyirem.m4a',
        ),
        const WordToken(
          text: 'Mən',
          role: GrammarRole.subject,
          audioUri: 'asset://audio/men.m4a',
        ),
        const WordToken(
          text: 'Alma',
          role: GrammarRole.directObject,
          audioUri: 'asset://audio/alma.m4a',
        ),
      ];
      final result = engine.process(tokens);
      // SOV order: Mən Alma İstəyirəm
      expect(result.audioUris, [
        'asset://audio/men.m4a',
        'asset://audio/alma.m4a',
        'asset://audio/isteyirem.m4a',
      ]);
    });

    test('12. Mix of words with/without audio → only non-null included', () {
      final tokens = [
        const WordToken(
          text: 'Mən',
          role: GrammarRole.subject,
          audioUri: 'asset://audio/men.m4a',
        ),
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
        const WordToken(
          text: 'İstəyirəm',
          role: GrammarRole.verb,
          audioUri: 'asset://audio/isteyirem.m4a',
        ),
      ];
      final result = engine.process(tokens);
      expect(result.audioUris, hasLength(2));
      expect(result.audioUris, [
        'asset://audio/men.m4a',
        'asset://audio/isteyirem.m4a',
      ]);
    });

    test('13. No audio on any word → empty audio list', () {
      final tokens = [
        const WordToken(text: 'Mən', role: GrammarRole.subject),
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
        const WordToken(text: 'İstəyirəm', role: GrammarRole.verb),
      ];
      final result = engine.process(tokens);
      expect(result.audioUris, isEmpty);
    });
  });

  group('SentenceBuilder workflow', () {
    test('14. Add 3 words → build → correct SOV sentence', () {
      builder.addWord(
        const WordToken(text: 'Gedirəm', role: GrammarRole.verb),
      );
      builder.addWord(
        const WordToken(text: 'Mən', role: GrammarRole.subject),
      );
      builder.addWord(
        const WordToken(text: 'Məktəb', role: GrammarRole.directObject),
      );

      final result = builder.build();
      expect(result.displayText, 'Mən Məktəb Gedirəm');
      expect(builder.length, 3);
    });

    test('15. Add 3 words → backspace → build → sentence without last word',
        () {
      builder.addWord(
        const WordToken(text: 'Mən', role: GrammarRole.subject),
      );
      builder.addWord(
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
      );
      builder.addWord(
        const WordToken(text: 'İstəyirəm', role: GrammarRole.verb),
      );

      builder.removeLastWord();
      expect(builder.length, 2);

      final result = builder.build();
      // Only subject + direct object remain, no verb
      expect(result.displayText, 'Mən Alma');
    });

    test('16. Add 3 words → clear → build → empty sentence', () {
      builder.addWord(
        const WordToken(text: 'Mən', role: GrammarRole.subject),
      );
      builder.addWord(
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
      );
      builder.addWord(
        const WordToken(text: 'İstəyirəm', role: GrammarRole.verb),
      );

      builder.clear();
      expect(builder.isEmpty, isTrue);

      final result = builder.build();
      expect(result.displayText, '');
      expect(result.orderedTokens, isEmpty);
    });

    test('17. Preview updates as words are added', () {
      builder.addWord(
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
      );
      expect(builder.preview(), 'Alma');

      builder.addWord(
        const WordToken(text: 'İstəyirəm', role: GrammarRole.verb),
      );
      // Preview should show SOV reordered: Alma İstəyirəm
      expect(builder.preview(), 'Alma İstəyirəm');

      builder.addWord(
        const WordToken(text: 'Mən', role: GrammarRole.subject),
      );
      // Preview should show SOV: Mən Alma İstəyirəm
      expect(builder.preview(), 'Mən Alma İstəyirəm');
    });

    test('18. addWordFromParams works correctly', () {
      builder.addWordFromParams(
        text: 'Su',
        role: GrammarRole.directObject,
        audioUri: 'asset://audio/su.m4a',
      );
      builder.addWordFromParams(
        text: 'Ver',
        role: GrammarRole.verb,
        audioUri: 'asset://audio/ver.m4a',
      );

      expect(builder.length, 2);
      expect(builder.rawTokens[0].text, 'Su');
      expect(builder.rawTokens[0].audioUri, 'asset://audio/su.m4a');

      final result = builder.build();
      expect(result.displayText, 'Su Ver');
      expect(result.audioUris, [
        'asset://audio/su.m4a',
        'asset://audio/ver.m4a',
      ]);
    });
  });

  group('Explanation output', () {
    test('19. SOV reordering generates explanation mentioning "SOV"', () {
      // Tap in wrong order: verb before object
      final tokens = [
        const WordToken(text: 'İstəyirəm', role: GrammarRole.verb),
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
      ];
      final result = engine.process(tokens);
      // Reordering happened: Alma İstəyirəm (object moved before verb)
      expect(result.explanation, contains('SOV'));
    });

    test('20. Roles are labeled in explanation (mübtəda, xəbər, tamamlıq)',
        () {
      final tokens = [
        const WordToken(text: 'Mən', role: GrammarRole.subject),
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
        const WordToken(text: 'İstəyirəm', role: GrammarRole.verb),
      ];
      final result = engine.process(tokens);
      // Already in SOV order, so no reorder mention, but roles should be labeled
      expect(result.explanation, contains('mübtəda'));
      expect(result.explanation, contains('xəbər'));
      expect(result.explanation, contains('tamamlıq'));
    });
  });

  group('Modifier tests', () {
    test('21. [Böyük] [Alma] [İstəyirəm] → modifier stays before noun', () {
      final tokens = [
        const WordToken(
          text: 'Böyük',
          role: GrammarRole.modifier,
          modifies: 'Alma',
        ),
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
        const WordToken(text: 'İstəyirəm', role: GrammarRole.verb),
      ];
      final result = engine.process(tokens);
      expect(result.displayText, 'Böyük Alma İstəyirəm');
      // Verify order: modifier, noun, verb
      expect(result.orderedTokens[0].text, 'Böyük');
      expect(result.orderedTokens[1].text, 'Alma');
      expect(result.orderedTokens[2].text, 'İstəyirəm');
    });

    test('modifier with subject and verb → S modifier O V', () {
      final tokens = [
        const WordToken(text: 'İstəyirəm', role: GrammarRole.verb),
        const WordToken(
          text: 'Böyük',
          role: GrammarRole.modifier,
          modifies: 'Alma',
        ),
        const WordToken(text: 'Mən', role: GrammarRole.subject),
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
      ];
      final result = engine.process(tokens);
      expect(result.displayText, 'Mən Böyük Alma İstəyirəm');
    });
  });

  group('Additional SOV ordering', () {
    test('adverb placed between subject and object', () {
      final tokens = [
        const WordToken(text: 'Mən', role: GrammarRole.subject),
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
        const WordToken(text: 'Tez', role: GrammarRole.adverb),
        const WordToken(text: 'İstəyirəm', role: GrammarRole.verb),
      ];
      final result = engine.process(tokens);
      // SOV order: Subject Adverb Object Verb
      expect(result.displayText, 'Mən Tez Alma İstəyirəm');
    });

    test('negation placed just before verb', () {
      final tokens = [
        const WordToken(text: 'Mən', role: GrammarRole.subject),
        const WordToken(text: 'Yox', role: GrammarRole.negation),
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
        const WordToken(text: 'İstəyirəm', role: GrammarRole.verb),
      ];
      final result = engine.process(tokens);
      // Negation comes after object, just before verb
      expect(result.displayText, 'Mən Alma Yox İstəyirəm');
    });

    test('question word placed near verb', () {
      final tokens = [
        const WordToken(text: 'Sən', role: GrammarRole.subject),
        const WordToken(text: 'Nə', role: GrammarRole.question),
        const WordToken(text: 'İstəyirsən', role: GrammarRole.verb),
      ];
      final result = engine.process(tokens);
      // Subject, then question near verb, then verb
      expect(result.displayText, 'Sən Nə İstəyirsən');
    });

    test('social word treated like direct object', () {
      final tokens = [
        const WordToken(text: 'Salam', role: GrammarRole.social),
      ];
      final result = engine.process(tokens);
      expect(result.displayText, 'Salam');
      expect(result.orderedTokens, hasLength(1));
    });

    test('indirect object comes before direct object', () {
      final tokens = [
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
        const WordToken(text: 'Ver', role: GrammarRole.verb),
        const WordToken(text: 'Mənə', role: GrammarRole.indirectObject),
      ];
      final result = engine.process(tokens);
      // IO before DO: Mənə Alma Ver
      expect(result.displayText, 'Mənə Alma Ver');
    });
  });

  group('SentenceBuilder convenience methods', () {
    test('getDisplayText returns processed display text', () {
      builder.addWord(
        const WordToken(text: 'Su', role: GrammarRole.directObject),
      );
      builder.addWord(
        const WordToken(text: 'Ver', role: GrammarRole.verb),
      );
      expect(builder.getDisplayText(), 'Su Ver');
    });

    test('getAudioSequence returns audio in SOV order', () {
      builder.addWord(
        const WordToken(
          text: 'İstəyirəm',
          role: GrammarRole.verb,
          audioUri: 'asset://audio/isteyirem.m4a',
        ),
      );
      builder.addWord(
        const WordToken(
          text: 'Alma',
          role: GrammarRole.directObject,
          audioUri: 'asset://audio/alma.m4a',
        ),
      );
      final audio = builder.getAudioSequence();
      expect(audio, [
        'asset://audio/alma.m4a',
        'asset://audio/isteyirem.m4a',
      ]);
    });

    test('rawTokens returns tokens in tap order, not SOV order', () {
      builder.addWord(
        const WordToken(text: 'İstəyirəm', role: GrammarRole.verb),
      );
      builder.addWord(
        const WordToken(text: 'Mən', role: GrammarRole.subject),
      );
      builder.addWord(
        const WordToken(text: 'Alma', role: GrammarRole.directObject),
      );
      // rawTokens preserves tap order
      expect(builder.rawTokens[0].text, 'İstəyirəm');
      expect(builder.rawTokens[1].text, 'Mən');
      expect(builder.rawTokens[2].text, 'Alma');
      // But build() returns SOV order
      expect(builder.build().displayText, 'Mən Alma İstəyirəm');
    });

    test('removeLastWord on empty builder does nothing', () {
      builder.removeLastWord();
      expect(builder.isEmpty, isTrue);
      expect(builder.length, 0);
    });
  });
}
