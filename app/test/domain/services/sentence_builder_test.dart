import 'package:flutter_test/flutter_test.dart';
import 'package:aac_app/domain/entities/grammar_variation.dart';
import 'package:aac_app/domain/services/az_word_reorder.dart';
import 'package:aac_app/domain/services/sentence_builder.dart';

void main() {
  late SentenceBuilder builder;

  setUp(() {
    builder = SentenceBuilder();
  });

  group('SentenceBuilder', () {
    test('starts empty', () {
      expect(builder.isEmpty, isTrue);
      expect(builder.length, 0);
      expect(builder.rawTokens, isEmpty);
    });

    test('addWord increases length', () {
      builder.addWord(
        const WordToken(text: 'alma', role: GrammarRole.directObject),
      );
      expect(builder.length, 1);
      expect(builder.isEmpty, isFalse);
    });

    test('removeLastWord decreases length', () {
      builder.addWord(
        const WordToken(text: 'alma', role: GrammarRole.directObject),
      );
      builder.addWord(
        const WordToken(text: 'su', role: GrammarRole.directObject),
      );
      expect(builder.length, 2);
      builder.removeLastWord();
      expect(builder.length, 1);
      expect(builder.rawTokens.first.text, 'alma');
    });

    test('removeLastWord on empty does nothing', () {
      builder.removeLastWord();
      expect(builder.length, 0);
      expect(builder.isEmpty, isTrue);
    });

    test('clear empties all tokens', () {
      builder.addWord(
        const WordToken(text: 'alma', role: GrammarRole.directObject),
      );
      builder.addWord(
        const WordToken(text: 'su', role: GrammarRole.directObject),
      );
      builder.clear();
      expect(builder.isEmpty, isTrue);
      expect(builder.length, 0);
    });

    test('build returns SentenceResult', () {
      builder.addWord(
        const WordToken(text: 'alma', role: GrammarRole.directObject),
      );
      builder.addWord(
        const WordToken(text: 'istəyirəm', role: GrammarRole.verb),
      );
      final result = builder.build();
      expect(result.displayText, 'alma istəyirəm');
      expect(result.orderedTokens, hasLength(2));
    });

    test('getDisplayText returns correct text', () {
      builder.addWord(
        const WordToken(text: 'su', role: GrammarRole.directObject),
      );
      builder.addWord(
        const WordToken(text: 'ver', role: GrammarRole.verb),
      );
      expect(builder.getDisplayText(), 'su ver');
    });

    test('getAudioSequence returns correct URIs', () {
      builder.addWord(const WordToken(
        text: 'alma',
        role: GrammarRole.directObject,
        audioUri: 'asset://audio/alma.m4a',
      ));
      builder.addWord(const WordToken(
        text: 'istəyirəm',
        role: GrammarRole.verb,
        audioUri: 'asset://audio/isteyirem.m4a',
      ));
      final uris = builder.getAudioSequence();
      expect(uris, [
        'asset://audio/alma.m4a',
        'asset://audio/isteyirem.m4a',
      ]);
    });

    test('preview returns text preview', () {
      builder.addWord(
        const WordToken(text: 'alma', role: GrammarRole.directObject),
      );
      builder.addWord(
        const WordToken(text: 'istəyirəm', role: GrammarRole.verb),
      );
      expect(builder.preview(), 'alma istəyirəm');
    });

    test('addWordFromParams works correctly', () {
      builder.addWordFromParams(
        text: 'su',
        role: GrammarRole.directObject,
        audioUri: 'asset://audio/su.m4a',
      );
      expect(builder.length, 1);
      expect(builder.rawTokens.first.text, 'su');
      expect(builder.rawTokens.first.role, GrammarRole.directObject);
      expect(builder.rawTokens.first.audioUri, 'asset://audio/su.m4a');
    });

    test('rawTokens returns unmodifiable list', () {
      builder.addWord(
        const WordToken(text: 'alma', role: GrammarRole.directObject),
      );
      final tokens = builder.rawTokens;
      expect(() => tokens.add(
        const WordToken(text: 'su', role: GrammarRole.directObject),
      ), throwsUnsupportedError);
    });
  });
}
