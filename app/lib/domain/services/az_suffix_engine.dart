/// Azerbaijani suffix/agglutination engine.
///
/// Applies morphological transformations (case suffixes, verb person agreement,
/// plurals, negation) to Azerbaijani words using vowel harmony rules.

import 'az_vowel_harmony.dart';

enum CaseType {
  nominative, // Base form (no suffix)
  accusative, // -(n)ı/i/u/ü  (direct object: "kitabı")
  dative, // -(y)a/ə      (to: "məktəbə")
  locative, // -da/də       (at/in: "evdə")
  ablative, // -dan/dən     (from: "məktəbdən")
  instrumental, // -la/lə       (with: "qələmlə")
}

enum PersonType {
  men, // Mən (I)
  sen, // Sən (You)
  o, // O (He/She)
  biz, // Biz (We)
  siz, // Siz (You pl)
  onlar, // Onlar (They)
}

class AzSuffixEngine {
  final AzVowelHarmony _harmony = AzVowelHarmony();

  static const _voicelessConsonants = {'k', 'p', 't', 'ç', 'ş', 'f', 'h', 's'};

  /// Apply a case suffix to a noun.
  String applyCaseSuffix(String word, CaseType caseType) {
    if (word.isEmpty) return word;

    switch (caseType) {
      case CaseType.nominative:
        return word;
      case CaseType.accusative:
        return _applyAccusative(word);
      case CaseType.dative:
        return _applyDative(word);
      case CaseType.locative:
        return _applyLocative(word);
      case CaseType.ablative:
        return _applyAblative(word);
      case CaseType.instrumental:
        return _applyInstrumental(word);
    }
  }

  /// Apply person agreement to a verb stem (present continuous tense).
  String applyPersonSuffix(String verbStem, PersonType person) {
    if (verbStem.isEmpty) return verbStem;

    final vowelClass = _harmony.classifyWord(verbStem);
    final isHard = vowelClass == VowelClass.hard;

    // Vowel-ending stems get buffer 'y'; consonant-ending stems used as-is
    final stem = _harmony.needsBufferConsonant(verbStem)
        ? '${verbStem}y'
        : verbStem;

    switch (person) {
      case PersonType.men:
        return '$stem${isHard ? 'ır' : 'ir'}${isHard ? 'a' : 'ə'}m';
      case PersonType.sen:
        return '$stem${isHard ? 'ır' : 'ir'}s${isHard ? 'a' : 'ə'}n';
      case PersonType.o:
        return '$stem${isHard ? 'ır' : 'ir'}';
      case PersonType.biz:
        return '$stem${isHard ? 'ırı' : 'iri'}${isHard ? 'q' : 'k'}';
      case PersonType.siz:
        return '$stem${isHard ? 'ırsını' : 'irsini'}z';
      case PersonType.onlar:
        return '$stem${isHard ? 'ır' : 'ir'}l${isHard ? 'a' : 'ə'}r';
    }
  }

  /// Make a noun plural (-lar/-lər).
  String makePlural(String word) {
    if (word.isEmpty) return word;
    final suffix = _harmony.selectSuffix(word, {
      VowelClass.hard: 'lar',
      VowelClass.soft: 'lər',
    });
    return '$word$suffix';
  }

  /// Make a verb negative by inserting -ma/-mə before the tense suffix.
  ///
  /// Simplified: handles present continuous forms like "gedir" → "getmir".
  /// Looks for the tense marker (-ır/-ir) and inserts negation before it.
  String makeNegative(String word) {
    if (word.isEmpty) return word;

    // Find the tense marker position (-ır or -ir)
    final irIndex = word.indexOf('ir');
    final hardIrIndex = word.indexOf('ır');
    final markerIndex = hardIrIndex >= 0 ? hardIrIndex : irIndex;

    if (markerIndex < 0) {
      // No tense marker found — append -ma/-mə to the stem
      final neg = _harmony.selectSuffix(word, {
        VowelClass.hard: 'ma',
        VowelClass.soft: 'mə',
      });
      return '$word$neg';
    }

    final stem = word.substring(0, markerIndex);
    final ending = word.substring(markerIndex);

    // Apply voicing assimilation: soften last consonant of stem if needed
    // e.g., "ged" + "ir" → stem is "ged", but negative is "get" + "mir"
    final softenedStem = _devoiceFinal(stem);

    final neg = _harmony.selectSuffix(stem, {
      VowelClass.hard: 'm',
      VowelClass.soft: 'm',
    });
    return '$softenedStem$neg$ending';
  }

  // --- Private helpers ---

  /// 4-way vowel harmony for accusative suffix.
  String _fourWayVowelSuffix(String word) {
    final lastVowel = _harmony.getLastVowel(word)?.toLowerCase();
    switch (lastVowel) {
      case 'a':
      case 'ı':
        return 'ı';
      case 'o':
      case 'u':
        return 'u';
      case 'e':
      case 'ə':
      case 'i':
        return 'i';
      case 'ö':
      case 'ü':
        return 'ü';
      default:
        return 'ı'; // fallback
    }
  }

  String _applyAccusative(String word) {
    final vowelSuffix = _fourWayVowelSuffix(word);
    if (_harmony.needsBufferConsonant(word)) {
      // After vowel: buffer 'y' + suffix for plain accusative
      return '${word}y$vowelSuffix';
    }
    return '$word$vowelSuffix';
  }

  String _applyDative(String word) {
    final suffix = _harmony.selectSuffix(word, {
      VowelClass.hard: 'a',
      VowelClass.soft: 'ə',
    });
    if (_harmony.needsBufferConsonant(word)) {
      return '${word}y$suffix';
    }
    return '$word$suffix';
  }

  String _applyLocative(String word) {
    final suffix = _harmony.selectSuffix(word, {
      VowelClass.hard: 'a',
      VowelClass.soft: 'ə',
    });
    final lastChar = word[word.length - 1].toLowerCase();
    final prefix = _voicelessConsonants.contains(lastChar) ? 't' : 'd';
    return '$word$prefix$suffix';
  }

  String _applyAblative(String word) {
    final suffix = _harmony.selectSuffix(word, {
      VowelClass.hard: 'an',
      VowelClass.soft: 'ən',
    });
    final lastChar = word[word.length - 1].toLowerCase();
    final prefix = _voicelessConsonants.contains(lastChar) ? 't' : 'd';
    return '$word$prefix$suffix';
  }

  String _applyInstrumental(String word) {
    final suffix = _harmony.selectSuffix(word, {
      VowelClass.hard: 'la',
      VowelClass.soft: 'lə',
    });
    if (_harmony.needsBufferConsonant(word)) {
      return '${word}y$suffix';
    }
    return '$word$suffix';
  }

  /// Devoice final consonant (d→t, b→p, g→k, c→ç) for negative forms.
  String _devoiceFinal(String stem) {
    if (stem.isEmpty) return stem;
    final last = stem[stem.length - 1];
    const devoiceMap = {'d': 't', 'b': 'p', 'g': 'k', 'c': 'ç'};
    final replacement = devoiceMap[last.toLowerCase()];
    if (replacement != null) {
      return stem.substring(0, stem.length - 1) + replacement;
    }
    return stem;
  }
}
