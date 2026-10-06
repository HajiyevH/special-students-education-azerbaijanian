import 'dart:convert';
import 'dart:io';
import 'package:aac_app/domain/entities/grammar_variation.dart';
import 'package:aac_app/domain/services/az_noun_morphology.dart';
import 'package:aac_app/domain/services/az_suffix_engine.dart';
import 'package:aac_app/domain/services/az_verb_morphology.dart';
import 'package:aac_app/domain/services/az_word_forms.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final verbs = AzVerbMorphology();
  final nouns = AzNounMorphology();
  final forms = AzWordForms();
  test('verb statements cover persons, tenses, negatives and compounds', () {
    expect(
      verbs.conjugate('getmək', AzTense.present, PersonType.sen),
      'gedirsən',
    );
    expect(
      verbs.conjugate(
        'getmək',
        AzTense.present,
        PersonType.biz,
        negative: true,
      ),
      'getmirik',
    );
    expect(verbs.conjugate('getmək', AzTense.past, PersonType.men), 'getdim');
    expect(
      verbs.conjugate('getmək', AzTense.future, PersonType.men),
      'gedəcəyəm',
    );
    expect(
      verbs.conjugate('getmək', AzTense.future, PersonType.onlar),
      'gedəcəklər',
    );
    expect(
      verbs.conjugate('getmək', AzTense.future, PersonType.biz, negative: true),
      'getməyəcəyik',
    );
    expect(
      verbs.conjugate('oynamaq', AzTense.present, PersonType.men),
      'oynayıram',
    );
    expect(
      verbs.conjugate('yemək', AzTense.present, PersonType.men),
      'yeyirəm',
    );
    expect(verbs.conjugate('içmək', AzTense.past, PersonType.siz), 'içdiniz');
    expect(
      verbs.conjugate('almaq', AzTense.future, PersonType.biz),
      'alacağıq',
    );
    expect(
      verbs.conjugate('kömək etmək', AzTense.present, PersonType.men),
      'kömək edirəm',
    );
    expect(
      verbs.conjugate(
        'kömək etmək',
        AzTense.present,
        PersonType.sen,
        negative: true,
      ),
      'kömək etmirsən',
    );
    expect(
      verbs.conjugate('kömək etmək', AzTense.future, PersonType.men),
      'kömək edəcəyəm',
    );
    expect(verbs.imperative('getmək', plural: true), 'gedin');
    expect(
      verbs.imperative('getmək', plural: true, negative: true),
      'getməyin',
    );
    expect(verbs.imperative('kömək etmək', plural: true), 'kömək edin');
    expect(verbs.resolveRoot('İstəyirəm', null), 'istəmək');
    expect(verbs.resolveRoot('unknown', null), isNull);
    expect(verbs.resolveRoot('unknown', 'maq'), isNull);
  });
  test(
    'noun harmony, lexical alternations, possessives and compound heads',
    () {
      expect(nouns.caseForm('qatıq', CaseType.accusative), 'qatığı');
      expect(nouns.caseForm('gəlincik', CaseType.dative), 'gəlinciyə');
      expect(nouns.caseForm('park', CaseType.dative), 'parka');
      expect(nouns.caseForm('kitab', CaseType.genitive), 'kitabın');
      expect(nouns.caseForm('su', CaseType.genitive), 'suyun');
      expect(nouns.caseForm('mən', CaseType.genitive), 'mənim');
      expect(nouns.caseForm('o', CaseType.instrumental), 'onunla');
      expect(nouns.possess('kitab', PersonType.men), 'kitabım');
      expect(nouns.possess('alma', PersonType.biz), 'almamız');
      expect(nouns.possess('su', PersonType.men), 'suyum');
      expect(nouns.possess('su', PersonType.o), 'suyu');
      expect(
        nouns.possess('kitab', PersonType.onlar, plural: true),
        'kitabları',
      );
      expect(nouns.caseForm('yataq otağı', CaseType.dative), 'yataq otağına');
      expect(nouns.plural('yataq otağı'), 'yataq otaqları');
      expect(nouns.possess('yataq otağı', PersonType.men), 'yataq otağım');
      expect(
        nouns.caseForm('oyun meydançası', CaseType.accusative),
        'oyun meydançasını',
      );
      expect(
        nouns.caseForm('kitabı', CaseType.dative, thirdPersonPossessed: true),
        'kitabına',
      );
      expect(nouns.root('Karandaşlar', null), 'karandaş');
    },
  );
  test(
    'all vocabulary has classified form behavior, with reviewed audio preserved',
    () {
      final seed =
          jsonDecode(File('assets/data/seed.json').readAsStringSync())
              as Map<String, dynamic>;
      for (final row in seed['cards'] as List<dynamic>) {
        final card = row as Map<String, dynamic>;
        final result = forms.generate(
          id: card['id'] as String,
          label: card['label_az'] as String,
          wordType: card['word_type'] as String,
          rootForm: card['root_form'] as String?,
        );
        expect(
          result.every((v) => v.form.trim().isNotEmpty),
          true,
          reason: card['id'] as String,
        );
        expect(result.map((v) => v.id).toSet().length, result.length);
        if (card['word_type'] == 'verb')
          expect(result, isNotEmpty, reason: card['id'] as String);
        if (card['word_type'] == 'social' ||
            const ['Harada?', 'Niyə?'].contains(card['label_az']))
          expect(result, isEmpty);
        if (const [
          'Daha çox',
          'Daha',
          'Çox',
          'Burada',
          'Orada',
        ].contains(card['label_az']))
          expect(result, isEmpty);
      }
      expect(
        forms
            .generate(id: 'what', label: 'Nə?', wordType: 'question')
            .map((v) => v.form),
        containsAll(['nəyi', 'nəyin', 'nəyə']),
      );
      expect(
        forms
            .generate(id: 'who', label: 'Kim?', wordType: 'question')
            .map((v) => v.form),
        containsAll(['kimi', 'kimin', 'kimə']),
      );
      expect(
        forms
            .generate(id: 'not', label: 'Deyil', wordType: 'adjective')
            .map((v) => v.form),
        containsAll(['deyiləm', 'deyilsən', 'deyilik', 'deyildirlər']),
      );
      const recorded = GrammarVariation(
        id: 'recorded',
        wordId: 'apple',
        form: 'almanı',
        label: 'Təsirlik',
        type: GrammarType.case_,
        audioUri: 'recorded.mp3',
        sortOrder: 0,
      );
      final merged = forms.merge([
        recorded,
      ], forms.generate(id: 'apple', label: 'Alma', wordType: 'noun'));
      expect(merged.where((v) => v.form == 'almanı').length, 1);
      expect(merged.first.audioUri, 'recorded.mp3');
      final bookForms = forms.generate(
        id: 'book',
        label: 'Kitab',
        wordType: 'noun',
      );
      expect(
        bookForms.where((v) => v.form == 'kitabın').map((v) => v.type),
        containsAll([GrammarType.case_, GrammarType.possessive]),
      );
      expect(
        forms.roleFor(
          recorded.copyWith(label: 'Yönlük', form: 'almaya'),
          GrammarRole.subject,
          'noun',
        ),
        GrammarRole.indirectObject,
      );
    },
  );
}
