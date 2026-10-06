import 'package:aac_app/domain/services/az_linguistic_engine.dart';
import 'package:aac_app/domain/services/az_suffix_engine.dart';
import 'package:aac_app/domain/services/az_word_reorder.dart';
import 'package:aac_app/domain/services/sentence_builder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final engine = AzLinguisticEngine();
  const go = WordToken(
    text: 'Get',
    role: GrammarRole.verb,
    verbRoot: 'getmək',
    audioUri: 'go.wav',
  );
  WordToken subject(String text) =>
      WordToken(text: text, role: GrammarRole.subject);
  for (final entry in {
    'Mən': 'gedirəm',
    'Sən': 'gedirsən',
    'O': 'gedir',
    'Biz': 'gedirik',
    'Siz': 'gedirsiniz',
    'Onlar': 'gedirlər',
  }.entries) {
    test(
      '${entry.key} changes an action to a present statement in either tap order',
      () {
        for (final tokens in [
          [go, subject(entry.key)],
          [subject(entry.key), go],
        ]) {
          final result = engine.process(tokens);
          expect(result.displayText, '${entry.key} ${entry.value}');
          expect(
            result.audioUris,
            isEmpty,
          ); // Never speak the command clip instead.
          expect(result.orderedTokens.last.requiresExactAudio, true);
        }
      },
    );
  }
  test('no subject keeps commands, and common request objects stay bare', () {
    expect(engine.process([go]).displayText, 'Get');
    expect(engine.process([go]).audioUris, ['go.wav']);
    const apple = WordToken(text: 'alma', role: GrammarRole.directObject);
    const want = WordToken(
      text: 'İstəyirəm',
      role: GrammarRole.verb,
      verbRoot: 'istəmək',
      audioUri: 'want.wav',
    );
    final result = engine.process([want, apple, subject('Mən')]);
    expect(result.displayText, 'Mən alma istəyirəm');
    expect(result.audioUris, [
      'want.wav',
    ]); // Same word can reuse its base clip.
    expect(engine.process([apple, go]).displayText, 'alma Get');
  });
  test('exact form audio and noun subjects use metadata', () {
    const recorded = WordToken(
      text: 'Get',
      role: GrammarRole.verb,
      verbRoot: 'getmək',
      audioUri: 'command.wav',
      formAudioUris: {'gedirəm': 'statement.wav'},
    );
    expect(engine.process([subject('Mən'), recorded]).audioUris, [
      'statement.wav',
    ]);
    const mom = WordToken(
      text: 'Ana',
      role: GrammarRole.subject,
      subjectPerson: PersonType.o,
    );
    expect(engine.process([mom, go]).displayText, 'Ana gedir');
    const moms = WordToken(
      text: 'Analar',
      role: GrammarRole.subject,
      subjectPerson: PersonType.onlar,
    );
    expect(engine.process([moms, go]).displayText, 'Analar gedirlər');
    const angry = WordToken(
      text: 'Qəzəbli',
      role: GrammarRole.modifier,
      adjectiveRoot: 'qəzəbli',
    );
    expect(engine.process([mom, angry]).displayText, 'Ana qəzəblidir');
  });
  test(
    'explicit tense choices, ambiguity and negation are not overwritten',
    () {
      const past = WordToken(
        text: 'getdim',
        role: GrammarRole.verb,
        requiresExactAudio: true,
        audioUri: 'past.wav',
      );
      expect(engine.process([subject('Mən'), past]).displayText, 'Mən getdim');
      expect(
        engine.process([subject('Mən'), subject('Sən'), go]).displayText,
        'Mən Sən Get',
      );
      expect(
        engine.process([subject('Unknown'), go]).displayText,
        'Unknown Get',
      );
      const not = WordToken(text: 'Deyil', role: GrammarRole.negation);
      expect(
        engine.process([subject('Mən'), not, go]).orderedTokens.last.text,
        'Get',
      );
    },
  );
  test(
    'compound action agrees and undo restores the command and base audio',
    () {
      const help = WordToken(
        text: 'Kömək et',
        role: GrammarRole.verb,
        verbRoot: 'kömək etmək',
      );
      expect(
        engine.process([subject('Sən'), help]).displayText,
        'Sən kömək edirsən',
      );
      final builder = SentenceBuilder();
      builder.addWord(go);
      builder.addWord(subject('Mən'));
      expect(builder.getDisplayText(), 'Mən gedirəm');
      builder.setFormAudio(go, {'gedirəm': 'me.wav'});
      expect(builder.getAudioSequence(), ['me.wav']);
      builder.removeLastWord();
      expect(builder.getDisplayText(), 'Get');
      expect(builder.getAudioSequence(), ['go.wav']);
      builder.addWord(subject('Sən'));
      expect(builder.getDisplayText(), 'Sən gedirsən');
      expect(builder.getAudioSequence(), isEmpty);
    },
  );
}
