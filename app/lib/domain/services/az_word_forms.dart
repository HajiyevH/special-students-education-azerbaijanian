import '../entities/grammar_variation.dart';
import 'az_noun_morphology.dart';
import 'az_predicate_agreement.dart';
import 'az_suffix_engine.dart';
import 'az_verb_morphology.dart';

/// Deterministic whole-word forms for the board and offline audio preparation.
/// No case or tense is guessed from meaning here: these are explicit choices.
class AzWordForms {
  final _noun = AzNounMorphology();
  final _verb = AzVerbMorphology();
  final _predicate = AzPredicateAgreement();
  static const caseLabels = {
    CaseType.nominative: 'Adlıq',
    CaseType.genitive: 'Yiyəlik',
    CaseType.accusative: 'Təsirlik',
    CaseType.dative: 'Yönlük',
    CaseType.locative: 'Yerlik',
    CaseType.ablative: 'Çıxışlıq',
    CaseType.instrumental: 'Birgəlik (ilə)',
  };
  static const tenseLabels = {
    AzTense.present: 'İndiki',
    AzTense.past: 'Keçmiş',
    AzTense.future: 'Gələcək',
  };

  List<GrammarVariation> generate({
    required String id,
    required String label,
    required String wordType,
    String? rootForm,
  }) {
    final result = <GrammarVariation>[];
    void add(String key, String form, String description, GrammarType type) {
      if (form.trim().isEmpty) return;
      result.add(
        GrammarVariation(
          id: '$id-auto-$key',
          wordId: id,
          form: form,
          label: description,
          type: type,
          sortOrder: result.length,
        ),
      );
    }

    final root = _noun.root(label, rootForm);
    if (wordType == 'question') {
      final question = root.replaceAll('?', '').trim();
      if (question == 'kim' || question == 'nə') {
        const whatForms = {
          CaseType.genitive: 'nəyin',
          CaseType.accusative: 'nəyi',
          CaseType.dative: 'nəyə',
          CaseType.locative: 'nədə',
          CaseType.ablative: 'nədən',
          CaseType.instrumental: 'nə ilə',
        };
        for (final type in CaseType.values.where(
          (t) => t != CaseType.nominative,
        )) {
          add(
            'question-${type.name}',
            question == 'nə'
                ? whatForms[type]!
                : _noun.caseForm(question, type),
            caseLabels[type]!,
            GrammarType.case_,
          );
        }
      }
      return result;
    }
    if (root == 'deyil') {
      for (final person in PersonType.values) {
        final pronoun = AzPredicateAgreement.pronouns[person.index];
        add(
          'negative-${person.name}',
          _predicate.agree(root, pronoun)!,
          pronoun,
          GrammarType.negative,
        );
      }
      return result;
    }
    if (wordType == 'verb') {
      final infinitive = _verb.resolveRoot(label, rootForm);
      if (infinitive == null) return result;
      for (final tense in AzTense.values) {
        for (final person in PersonType.values) {
          final pronoun = AzPredicateAgreement.pronouns[person.index];
          for (final negative in [false, true]) {
            add(
              '${tense.name}-${person.name}-$negative',
              _verb.conjugate(infinitive, tense, person, negative: negative),
              '${tenseLabels[tense]} · $pronoun${negative ? ' · İnkar' : ''}',
              negative ? GrammarType.negative : GrammarType.tense,
            );
          }
        }
      }
      for (final plural in [false, true]) {
        for (final negative in [false, true]) {
          add(
            'command-$plural-$negative',
            _verb.imperative(infinitive, plural: plural, negative: negative),
            '${plural ? 'siz' : 'sən'}${negative ? ' · İnkar' : ''}',
            GrammarType.imperative,
          );
        }
      }
      return result;
    }
    if (wordType == 'noun' && root != 'bayırda') {
      add('base', root, 'Adlıq', GrammarType.case_);
      add('plural', _noun.plural(root), 'Cəm', GrammarType.plural);
      for (final type in CaseType.values.where(
        (t) => t != CaseType.nominative,
      )) {
        add(
          'case-${type.name}',
          _noun.caseForm(root, type),
          caseLabels[type]!,
          GrammarType.case_,
        );
        final plural = _noun.plural(root);
        add(
          'plural-case-${type.name}',
          _noun.caseForm(
            plural,
            type,
            thirdPersonPossessed: AzNounMorphology.compoundHeads.containsKey(
              root,
            ),
          ),
          'Cəm · ${caseLabels[type]}',
          GrammarType.case_,
        );
      }
      for (final person in PersonType.values) {
        add(
          'possess-${person.name}',
          _noun.possess(root, person),
          AzPredicateAgreement.pronouns[person.index],
          GrammarType.possessive,
        );
      }
    } else if (wordType == 'pronoun' &&
        AzPredicateAgreement.pronouns.contains(root)) {
      for (final type in CaseType.values.where(
        (t) => t != CaseType.nominative,
      )) {
        add(
          'case-${type.name}',
          _noun.caseForm(root, type),
          caseLabels[type]!,
          GrammarType.case_,
        );
      }
      return result;
    } else if (wordType != 'adjective') {
      // Greetings, question words and discourse words stay unchanged.
      return result;
    }
    if (root == 'bayırda' || const {'burada', 'orada'}.contains(root))
      return result;
    for (final person in PersonType.values) {
      final pronoun = AzPredicateAgreement.pronouns[person.index];
      final form = _predicate.agree(root, pronoun);
      if (form == null) continue;
      add('predicate-${person.name}', form, pronoun, GrammarType.person);
      add(
        'predicate-negative-${person.name}',
        '$root ${_predicate.agree('deyil', pronoun)!}',
        pronoun,
        GrammarType.negative,
      );
    }
    return result;
  }

  /// Stored forms carry reviewed audio and take precedence over generated ones.
  List<GrammarVariation> merge(
    List<GrammarVariation> stored,
    List<GrammarVariation> generated,
  ) {
    final known = stored.map((v) => '${v.type.name}|${v.form}').toSet();
    return [
      ...stored,
      ...generated.where((v) => !known.contains('${v.type.name}|${v.form}')),
    ];
  }

  GrammarRole roleFor(
    GrammarVariation form,
    GrammarRole original,
    String wordType,
  ) {
    if (form.type == GrammarType.case_) {
      if (form.label == 'Adlıq') return original;
      if (form.label.contains('Yiyəlik')) return GrammarRole.modifier;
      if (form.label.contains('Yönlük')) return GrammarRole.indirectObject;
      if (form.label.contains('Yerlik') ||
          form.label.contains('Çıxışlıq') ||
          form.label.contains('Birgəlik'))
        return GrammarRole.adverb;
      return GrammarRole.directObject;
    }
    if (wordType == 'verb' ||
        form.type == GrammarType.person ||
        form.type == GrammarType.negative)
      return GrammarRole.verb;
    if (form.type == GrammarType.possessive || form.type == GrammarType.plural)
      return original;
    return original;
  }
}
