import 'package:flutter_test/flutter_test.dart';
import 'package:aac_app/domain/services/az_vowel_harmony.dart';

void main() {
  late AzVowelHarmony engine;

  setUp(() {
    engine = AzVowelHarmony();
  });

  group('isHardVowel', () {
    test('classifies each hard vowel correctly', () {
      for (final v in ['a', 'ı', 'o', 'u']) {
        expect(engine.isHardVowel(v), isTrue, reason: '$v should be hard');
      }
    });

    test('rejects soft vowels', () {
      for (final v in ['e', 'ə', 'i', 'ö', 'ü']) {
        expect(engine.isHardVowel(v), isFalse, reason: '$v should not be hard');
      }
    });
  });

  group('isSoftVowel', () {
    test('classifies each soft vowel correctly', () {
      for (final v in ['e', 'ə', 'i', 'ö', 'ü']) {
        expect(engine.isSoftVowel(v), isTrue, reason: '$v should be soft');
      }
    });

    test('rejects hard vowels', () {
      for (final v in ['a', 'ı', 'o', 'u']) {
        expect(engine.isSoftVowel(v), isFalse, reason: '$v should not be soft');
      }
    });
  });

  group('isVowel', () {
    test('recognises all 9 vowels', () {
      for (final v in ['a', 'ı', 'o', 'u', 'e', 'ə', 'i', 'ö', 'ü']) {
        expect(engine.isVowel(v), isTrue, reason: '$v should be a vowel');
      }
    });

    test('rejects consonants', () {
      for (final c in ['b', 'ç', 'ş', 'ğ', 'k']) {
        expect(engine.isVowel(c), isFalse, reason: '$c should not be a vowel');
      }
    });
  });

  group('getLastVowel', () {
    test('alma → a', () {
      expect(engine.getLastVowel('alma'), equals('a'));
    });

    test('kitab → a', () {
      expect(engine.getLastVowel('kitab'), equals('a'));
    });

    test('süd → ü', () {
      expect(engine.getLastVowel('süd'), equals('ü'));
    });

    test('məktəb → ə', () {
      expect(engine.getLastVowel('məktəb'), equals('ə'));
    });

    test('empty string → null', () {
      expect(engine.getLastVowel(''), isNull);
    });

    test('no vowels → null', () {
      expect(engine.getLastVowel('brk'), isNull);
    });
  });

  group('classifyWord', () {
    test('alma → hard', () {
      expect(engine.classifyWord('alma'), equals(VowelClass.hard));
    });

    test('məktəb → soft', () {
      expect(engine.classifyWord('məktəb'), equals(VowelClass.soft));
    });

    test('ev → soft', () {
      expect(engine.classifyWord('ev'), equals(VowelClass.soft));
    });

    test('su → hard', () {
      expect(engine.classifyWord('su'), equals(VowelClass.hard));
    });

    test('empty string defaults to hard', () {
      expect(engine.classifyWord(''), equals(VowelClass.hard));
    });

    test('no vowels defaults to hard', () {
      expect(engine.classifyWord('brk'), equals(VowelClass.hard));
    });
  });

  group('selectSuffix', () {
    final locativeSuffixes = {
      VowelClass.hard: 'da',
      VowelClass.soft: 'də',
    };

    test('alma + locative → da', () {
      expect(engine.selectSuffix('alma', locativeSuffixes), equals('da'));
    });

    test('ev + locative → də', () {
      expect(engine.selectSuffix('ev', locativeSuffixes), equals('də'));
    });

    test('su + locative → da', () {
      expect(engine.selectSuffix('su', locativeSuffixes), equals('da'));
    });

    test('süd + locative → də', () {
      expect(engine.selectSuffix('süd', locativeSuffixes), equals('də'));
    });
  });

  group('needsBufferConsonant', () {
    test('su ends in vowel → true', () {
      expect(engine.needsBufferConsonant('su'), isTrue);
    });

    test('kitab ends in consonant → false', () {
      expect(engine.needsBufferConsonant('kitab'), isFalse);
    });

    test('alma ends in vowel → true', () {
      expect(engine.needsBufferConsonant('alma'), isTrue);
    });

    test('empty string → false', () {
      expect(engine.needsBufferConsonant(''), isFalse);
    });
  });

  group('getBufferConsonant', () {
    test('general → y', () {
      expect(engine.getBufferConsonant(SuffixType.general), equals('y'));
    });

    test('possessive → n', () {
      expect(engine.getBufferConsonant(SuffixType.possessive), equals('n'));
    });
  });

  group('case insensitive', () {
    test('uppercase vowels are recognised', () {
      expect(engine.isVowel('A'), isTrue);
      expect(engine.isHardVowel('O'), isTrue);
      expect(engine.isSoftVowel('Ə'), isTrue);
    });

    test('classifyWord works with mixed case', () {
      expect(engine.classifyWord('ALMA'), equals(VowelClass.hard));
      expect(engine.classifyWord('Məktəb'), equals(VowelClass.soft));
    });
  });

  group('special Azerbaijani characters', () {
    test('ə (schwa) is correctly soft', () {
      expect(engine.isSoftVowel('ə'), isTrue);
      expect(engine.isHardVowel('ə'), isFalse);
    });

    test('ı (dotless i) is correctly hard', () {
      expect(engine.isHardVowel('ı'), isTrue);
      expect(engine.isSoftVowel('ı'), isFalse);
    });
  });
}
