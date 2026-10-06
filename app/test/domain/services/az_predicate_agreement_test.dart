import 'package:aac_app/domain/services/az_predicate_agreement.dart';
import 'package:aac_app/domain/services/az_linguistic_engine.dart';
import 'package:aac_app/domain/services/az_word_reorder.dart';
import 'package:aac_app/domain/services/sentence_builder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final agreement = AzPredicateAgreement();
  final engine = AzLinguisticEngine();
  const angry = WordToken(
    text: 'Qəzəbli',
    role: GrammarRole.modifier,
    adjectiveRoot: 'qəzəbli',
    audioUri: 'asset://angry.wav',
  );
  WordToken subject(String text) =>
      WordToken(text: text, role: GrammarRole.subject);

  for (final entry in {
    'mən': 'qəzəbliyəm',
    'sən': 'qəzəblisən',
    'o': 'qəzəblidir',
    'biz': 'qəzəbliyik',
    'siz': 'qəzəblisiniz',
    'onlar': 'qəzəblidirlər',
  }.entries) {
    test('${entry.key} agrees with qəzəbli in either tap order', () {
      expect(agreement.agree('Qəzəbli', entry.key), entry.value);
      for (final tokens in [
        [subject(entry.key), angry],
        [angry, subject(entry.key)],
      ]) {
        expect(
          engine.process(tokens).displayText,
          '${entry.key} ${entry.value}',
        );
        expect(engine.preview(tokens), '${entry.key} ${entry.value}');
      }
    });
  }
  test('consonant stems, rounded vowels and lexical alternations', () {
    expect(agreement.agree('Xoşbəxt', 'mən'), 'xoşbəxtəm');
    expect(agreement.agree('Yorğun', 'biz'), 'yorğunuq');
    expect(agreement.agree('Yorğun', 'siz'), 'yorğunsunuz');
    expect(agreement.agree('Güclü', 'biz'), 'güclüyük');
    expect(agreement.agree('Güclü', 'onlar'), 'güclüdürlər');
    expect(agreement.agree('Xəstə', 'mən'), 'xəstəyəm');
    expect(agreement.agree('Kiçik', 'mən'), 'kiçiyəm');
    expect(agreement.agree('Böyük', 'biz'), 'böyüyük');
    expect(agreement.agree('Soyuq', 'mən'), 'soyuğam');
    expect(agreement.agree('Ac', 'sən'), 'acsan');
  });
  test(
    'attributive adjectives, explicit forms and ambiguous clauses stay unchanged',
    () {
      const child = WordToken(text: 'uşaq', role: GrammarRole.directObject);
      expect(engine.process([angry, child]).displayText, 'Qəzəbli uşaq');
      expect(
        engine.process([subject('mən'), angry, child]).displayText,
        'mən Qəzəbli uşaq',
      );
      expect(
        engine.process([subject('mən'), angry, subject('sən')]).displayText,
        'mən sən Qəzəbli',
      );
      expect(
        engine.process([
          subject('mən'),
          const WordToken(text: 'qəzəbliyəm', role: GrammarRole.modifier),
        ]).displayText,
        'mən qəzəbliyəm',
      );
      expect(
        engine.process([subject('Əli'), angry]).displayText,
        'Əli Qəzəbli',
      );
      expect(engine.process([angry]).displayText, 'Qəzəbli');
    },
  );
  test('inflection never reuses bare audio; exact form audio is selected', () {
    expect(engine.process([subject('mən'), angry]).audioUris, isEmpty);
    const recorded = WordToken(
      text: 'Qəzəbli',
      role: GrammarRole.modifier,
      adjectiveRoot: 'qəzəbli',
      audioUri: 'base.wav',
      formAudioUris: {'qəzəbliyəm': 'i.wav', 'qəzəblisən': 'you.wav'},
    );
    expect(engine.process([subject('sən'), recorded]).audioUris, ['you.wav']);
  });
  test(
    'undo recomputes from base tokens; late audio never revives cleared words',
    () {
      final builder = SentenceBuilder();
      builder.addWord(angry);
      builder.addWord(subject('mən'));
      expect(builder.getDisplayText(), 'mən qəzəbliyəm');
      builder.removeLastWord();
      builder.addWord(subject('sən'));
      expect(builder.getDisplayText(), 'sən qəzəblisən');
      builder.setFormAudio(angry, {'qəzəblisən': 'you.wav'});
      expect(builder.getAudioSequence(), ['you.wav']);
      builder.clear();
      builder.setFormAudio(angry, {'qəzəblisən': 'you.wav'});
      expect(builder.isEmpty, true);
    },
  );
}
