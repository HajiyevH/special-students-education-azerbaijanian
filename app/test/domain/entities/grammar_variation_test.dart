import 'package:flutter_test/flutter_test.dart';
import 'package:aac_app/domain/entities/grammar_variation.dart';

void main() {
  group('GrammarVariation', () {
    test('creates with required fields', () {
      final variation = GrammarVariation(
        id: 'v1',
        wordId: 'w1',
        form: 'getdi',
        label: 'Keçmiş zaman',
        type: GrammarType.tense,
      );

      expect(variation.id, 'v1');
      expect(variation.wordId, 'w1');
      expect(variation.form, 'getdi');
      expect(variation.label, 'Keçmiş zaman');
      expect(variation.type, GrammarType.tense);
      expect(variation.audioUri, isNull);
      expect(variation.sortOrder, 0);
    });

    test('creates with all fields', () {
      final variation = GrammarVariation(
        id: 'v2',
        wordId: 'w1',
        form: 'almanı',
        label: 'Təsirlik hal',
        type: GrammarType.case_,
        audioUri: 'asset://audio/almani.m4a',
        sortOrder: 2,
      );

      expect(variation.audioUri, 'asset://audio/almani.m4a');
      expect(variation.sortOrder, 2);
    });

    test('copyWith returns new instance with updated fields', () {
      final original = GrammarVariation(
        id: 'v1',
        wordId: 'w1',
        form: 'gedir',
        label: 'İndiki zaman',
        type: GrammarType.tense,
      );

      final copied = original.copyWith(
        form: 'getdi',
        label: 'Keçmiş zaman',
        audioUri: 'asset://audio/getdi.m4a',
        sortOrder: 1,
      );

      expect(copied.id, 'v1');
      expect(copied.wordId, 'w1');
      expect(copied.form, 'getdi');
      expect(copied.label, 'Keçmiş zaman');
      expect(copied.type, GrammarType.tense);
      expect(copied.audioUri, 'asset://audio/getdi.m4a');
      expect(copied.sortOrder, 1);
    });

    test('copyWith preserves fields when not specified', () {
      final original = GrammarVariation(
        id: 'v1',
        wordId: 'w1',
        form: 'gedir',
        label: 'İndiki zaman',
        type: GrammarType.tense,
        audioUri: 'asset://audio/gedir.m4a',
        sortOrder: 3,
      );

      final copied = original.copyWith();

      expect(copied, equals(original));
    });

    test('equality works correctly', () {
      final a = GrammarVariation(
        id: 'v1',
        wordId: 'w1',
        form: 'gedir',
        label: 'İndiki zaman',
        type: GrammarType.tense,
      );
      final b = GrammarVariation(
        id: 'v1',
        wordId: 'w1',
        form: 'gedir',
        label: 'İndiki zaman',
        type: GrammarType.tense,
      );
      final c = GrammarVariation(
        id: 'v2',
        wordId: 'w1',
        form: 'getdi',
        label: 'Keçmiş zaman',
        type: GrammarType.tense,
      );

      expect(a, equals(b));
      expect(a, isNot(equals(c)));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('toString includes key fields', () {
      final variation = GrammarVariation(
        id: 'v1',
        wordId: 'w1',
        form: 'gedir',
        label: 'İndiki zaman',
        type: GrammarType.tense,
      );

      final str = variation.toString();
      expect(str, contains('v1'));
      expect(str, contains('gedir'));
      expect(str, contains('GrammarType.tense'));
    });
  });

  group('GrammarType', () {
    test('has all expected values', () {
      expect(GrammarType.values, containsAll([
        GrammarType.tense,
        GrammarType.case_,
        GrammarType.plural,
        GrammarType.possessive,
        GrammarType.person,
        GrammarType.negative,
        GrammarType.imperative,
      ]));
      expect(GrammarType.values.length, 7);
    });
  });

  group('PriorityLevel', () {
    test('has all expected values', () {
      expect(PriorityLevel.values, containsAll([
        PriorityLevel.level1,
        PriorityLevel.level2,
        PriorityLevel.storage,
      ]));
      expect(PriorityLevel.values.length, 3);
    });
  });

  group('GrammarRole', () {
    test('has all expected values', () {
      expect(GrammarRole.values, containsAll([
        GrammarRole.subject,
        GrammarRole.directObject,
        GrammarRole.indirectObject,
        GrammarRole.verb,
        GrammarRole.modifier,
        GrammarRole.adverb,
        GrammarRole.question,
        GrammarRole.negation,
        GrammarRole.social,
      ]));
      expect(GrammarRole.values.length, 9);
    });
  });

  group('GrammarRoleParser', () {
    test('fromString parses all valid values', () {
      expect(GrammarRoleParser.fromString('subject'), GrammarRole.subject);
      expect(GrammarRoleParser.fromString('directObject'), GrammarRole.directObject);
      expect(GrammarRoleParser.fromString('indirectObject'), GrammarRole.indirectObject);
      expect(GrammarRoleParser.fromString('verb'), GrammarRole.verb);
      expect(GrammarRoleParser.fromString('modifier'), GrammarRole.modifier);
      expect(GrammarRoleParser.fromString('adverb'), GrammarRole.adverb);
      expect(GrammarRoleParser.fromString('question'), GrammarRole.question);
      expect(GrammarRoleParser.fromString('negation'), GrammarRole.negation);
      expect(GrammarRoleParser.fromString('social'), GrammarRole.social);
    });

    test('fromString returns directObject for null', () {
      expect(GrammarRoleParser.fromString(null), GrammarRole.directObject);
    });

    test('fromString returns directObject for empty string', () {
      expect(GrammarRoleParser.fromString(''), GrammarRole.directObject);
    });

    test('fromString returns directObject for invalid value', () {
      expect(GrammarRoleParser.fromString('nonexistent'), GrammarRole.directObject);
    });
  });

  group('PriorityLevelParser', () {
    test('fromString parses all valid values', () {
      expect(PriorityLevelParser.fromString('level1'), PriorityLevel.level1);
      expect(PriorityLevelParser.fromString('level2'), PriorityLevel.level2);
      expect(PriorityLevelParser.fromString('storage'), PriorityLevel.storage);
    });

    test('fromString returns level1 for null', () {
      expect(PriorityLevelParser.fromString(null), PriorityLevel.level1);
    });

    test('fromString returns level1 for empty string', () {
      expect(PriorityLevelParser.fromString(''), PriorityLevel.level1);
    });

    test('fromString returns level1 for invalid value', () {
      expect(PriorityLevelParser.fromString('nonexistent'), PriorityLevel.level1);
    });
  });
}
