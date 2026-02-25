import 'package:flutter_test/flutter_test.dart';
import 'package:aac_app/domain/services/az_suffix_engine.dart';

void main() {
  late AzSuffixEngine engine;

  setUp(() {
    engine = AzSuffixEngine();
  });

  group('Nominative', () {
    test('returns word unchanged', () {
      expect(engine.applyCaseSuffix('kitab', CaseType.nominative), 'kitab');
    });
  });

  group('Accusative', () {
    test('kitab → kitabı (hard, after consonant)', () {
      expect(engine.applyCaseSuffix('kitab', CaseType.accusative), 'kitabı');
    });

    test('ev → evi (soft, after consonant)', () {
      expect(engine.applyCaseSuffix('ev', CaseType.accusative), 'evi');
    });

    test('su → suyu (after vowel, y buffer)', () {
      expect(engine.applyCaseSuffix('su', CaseType.accusative), 'suyu');
    });

    test('alma → almanı (after vowel, y buffer, hard)', () {
      // alma ends with 'a' (vowel) → buffer 'y' + ı
      expect(engine.applyCaseSuffix('alma', CaseType.accusative), 'almayı');
    });

    test('süd → südü (rounded front vowel)', () {
      expect(engine.applyCaseSuffix('süd', CaseType.accusative), 'südü');
    });

    test('qol → qolu (rounded back vowel)', () {
      expect(engine.applyCaseSuffix('qol', CaseType.accusative), 'qolu');
    });
  });

  group('Dative', () {
    test('məktəb → məktəbə (soft)', () {
      expect(engine.applyCaseSuffix('məktəb', CaseType.dative), 'məktəbə');
    });

    test('ev → evə (soft)', () {
      expect(engine.applyCaseSuffix('ev', CaseType.dative), 'evə');
    });

    test('baba → babaya (after vowel, hard)', () {
      expect(engine.applyCaseSuffix('baba', CaseType.dative), 'babaya');
    });

    test('kitab → kitaba (hard)', () {
      expect(engine.applyCaseSuffix('kitab', CaseType.dative), 'kitaba');
    });
  });

  group('Locative', () {
    test('ev → evdə (voiced consonant, soft)', () {
      expect(engine.applyCaseSuffix('ev', CaseType.locative), 'evdə');
    });

    test('məktəb → məktəbdə (voiced consonant, soft)', () {
      expect(engine.applyCaseSuffix('məktəb', CaseType.locative), 'məktəbdə');
    });

    test('kitab → kitabda (voiced consonant, hard)', () {
      expect(engine.applyCaseSuffix('kitab', CaseType.locative), 'kitabda');
    });

    test(
      'at → atta → should be "atda" — wait, t is voiceless → atta? No: -ta',
      () {
        // 't' is voiceless → -ta (hard word)
        expect(engine.applyCaseSuffix('at', CaseType.locative), 'atta');
      },
    );

    test('küçə → küçədə (after vowel, soft)', () {
      expect(engine.applyCaseSuffix('küçə', CaseType.locative), 'küçədə');
    });
  });

  group('Ablative', () {
    test('ev → evdən (voiced, soft)', () {
      expect(engine.applyCaseSuffix('ev', CaseType.ablative), 'evdən');
    });

    test('məktəb → məktəbdən (voiced, soft)', () {
      expect(engine.applyCaseSuffix('məktəb', CaseType.ablative), 'məktəbdən');
    });

    test('kitab → kitabdan (voiced, hard)', () {
      expect(engine.applyCaseSuffix('kitab', CaseType.ablative), 'kitabdan');
    });

    test('at → attan (voiceless, hard)', () {
      expect(engine.applyCaseSuffix('at', CaseType.ablative), 'attan');
    });
  });

  group('Instrumental', () {
    test('qələm → qələmlə (consonant, soft)', () {
      expect(engine.applyCaseSuffix('qələm', CaseType.instrumental), 'qələmlə');
    });

    test('baba → babayla (vowel, hard)', () {
      expect(engine.applyCaseSuffix('baba', CaseType.instrumental), 'babayla');
    });

    test('kitab → kitabla (consonant, hard)', () {
      expect(engine.applyCaseSuffix('kitab', CaseType.instrumental), 'kitabla');
    });

    test('ev → evlə (consonant, soft)', () {
      expect(engine.applyCaseSuffix('ev', CaseType.instrumental), 'evlə');
    });
  });

  group('Plural', () {
    test('kitab → kitablar (hard)', () {
      expect(engine.makePlural('kitab'), 'kitablar');
    });

    test('ev → evlər (soft)', () {
      expect(engine.makePlural('ev'), 'evlər');
    });

    test('alma → almalar (hard)', () {
      expect(engine.makePlural('alma'), 'almalar');
    });

    test('güzgü → güzgülər (soft)', () {
      expect(engine.makePlural('güzgü'), 'güzgülər');
    });
  });

  group('Person suffix', () {
    test('istə (soft) + men → istəyirəm', () {
      expect(engine.applyPersonSuffix('istə', PersonType.men), 'istəyirəm');
    });

    test('istə (soft) + sen → istəyirsən', () {
      expect(engine.applyPersonSuffix('istə', PersonType.sen), 'istəyirsən');
    });

    test('istə (soft) + o → istəyir', () {
      expect(engine.applyPersonSuffix('istə', PersonType.o), 'istəyir');
    });

    test('yaz (hard) + men → yazıram', () {
      expect(engine.applyPersonSuffix('yaz', PersonType.men), 'yazıram');
    });

    test('yaz (hard) + biz → yazırıq', () {
      expect(engine.applyPersonSuffix('yaz', PersonType.biz), 'yazırıq');
    });

    test('yaz (hard) + onlar → yazırlar', () {
      expect(engine.applyPersonSuffix('yaz', PersonType.onlar), 'yazırlar');
    });
  });

  group('Negative', () {
    test('gedir → getmir (devoice d→t)', () {
      expect(engine.makeNegative('gedir'), 'getmir');
    });

    test('yazır → yazmır', () {
      expect(engine.makeNegative('yazır'), 'yazmır');
    });
  });

  group('Edge cases', () {
    test('empty string returns empty for case suffix', () {
      expect(engine.applyCaseSuffix('', CaseType.accusative), '');
    });

    test('empty string returns empty for plural', () {
      expect(engine.makePlural(''), '');
    });

    test('empty string returns empty for person suffix', () {
      expect(engine.applyPersonSuffix('', PersonType.men), '');
    });

    test('single character word', () {
      // 'o' is a vowel → accusative with buffer
      expect(engine.applyCaseSuffix('o', CaseType.accusative), 'oyu');
    });
  });
}
