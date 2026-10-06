/// Azerbaijani suffix/agglutination engine.
///
/// Applies morphological transformations (case suffixes, verb person agreement,
/// plurals, negation) to Azerbaijani words using vowel harmony rules.

import 'az_vowel_harmony.dart';
import 'az_stem_rules.dart';

enum CaseType {
  nominative, // Base form (no suffix)
  accusative, // -(n)ı/i/u/ü  (direct object: "kitabı")
  dative, // -(y)a/ə      (to: "məktəbə")
  locative, // -da/də       (at/in: "evdə")
  ablative, // -dan/dən     (from: "məktəbdən")
  instrumental, // -la/lə       (with: "qələmlə")
  genitive, // -(n)ın/in/un/ün (whose)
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
      case CaseType.genitive:
        const pronouns = {
          'mən': 'mənim',
          'sən': 'sənin',
          'biz': 'bizim',
          'siz': 'sizin',
          'o': 'onun',
        };
        if (pronouns.containsKey(word)) return pronouns[word]!;
        final high = _fourWayVowelSuffix(word);
        final stem = _harmony.needsBufferConsonant(word)
            ? '$word${word == 'su' ? 'y' : 'n'}'
            : AzStemRules.beforeVowel(word);
        return '$stem${high}n';
    }
  }

  /// Apply person agreement to a verb stem (present continuous tense).
  String applyPersonSuffix(String verbStem, PersonType person) {
    if (verbStem.isEmpty) return verbStem;

    final vowelClass = _harmony.classifyWord(verbStem);
    final isHard = vowelClass == VowelClass.hard;

    // Vowel-ending stems get buffer 'y'; consonant-ending stems used as-is
    final stem =
        const {'get': 'ged', 'et': 'ed'}[verbStem] ??
        (_harmony.needsBufferConsonant(verbStem) ? '${verbStem}y' : verbStem);
    final tense = '${_fourWayVowelSuffix(verbStem)}r';
    final highVowel = _fourWayVowelSuffix(verbStem);

    switch (person) {
      case PersonType.men:
        return '$stem$tense${isHard ? 'a' : 'ə'}m';
      case PersonType.sen:
        return '$stem${tense}s${isHard ? 'a' : 'ə'}n';
      case PersonType.o:
        return '$stem$tense';
      case PersonType.biz:
        return '$stem$tense$highVowel${isHard ? 'q' : 'k'}';
      case PersonType.siz:
        return '$stem${tense}s${highVowel}n${highVowel}z';
      case PersonType.onlar:
        return '$stem${tense}l${isHard ? 'a' : 'ə'}r';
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
    final match = RegExp(
      r'^(.*?)(ır|ir|ur|ür)(am|əm|san|sən|ıq|ik|uq|ük|sınız|siniz|sunuz|sünüz|lar|lər)?$',
    ).firstMatch(word);

    if (match == null) {
      // No tense marker found — append -ma/-mə to the stem
      final neg = _harmony.selectSuffix(word, {
        VowelClass.hard: 'ma',
        VowelClass.soft: 'mə',
      });
      return '$word$neg';
    }

    var stem = match.group(1)!;
    final ending = '${match.group(2)}${match.group(3) ?? ''}';
    if (stem.endsWith('y') &&
        stem.length > 1 &&
        _harmony.isVowel(stem[stem.length - 2])) {
      stem = stem.substring(0, stem.length - 1);
    }

    // Apply voicing assimilation: soften last consonant of stem if needed
    // e.g., "ged" + "ir" → stem is "ged", but negative is "get" + "mir"
    final softenedStem =
        const {'ged': 'get', 'ed': 'et', 'qayıd': 'qayıt'}[stem] ?? stem;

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
    const pronouns = {'mən': 'məni', 'sən': 'səni', 'o': 'onu'};
    if (pronouns.containsKey(word)) return pronouns[word]!;
    final vowelSuffix = _fourWayVowelSuffix(word);
    if (_harmony.needsBufferConsonant(word)) {
      // Azerbaijani uses n after vowels; su has the lexical form suyu.
      return '$word${word == 'su' ? 'y' : 'n'}$vowelSuffix';
    }
    return '${AzStemRules.beforeVowel(word)}$vowelSuffix';
  }

  String _applyDative(String word) {
    if (word == 'o') return 'ona';
    final suffix = _harmony.selectSuffix(word, {
      VowelClass.hard: 'a',
      VowelClass.soft: 'ə',
    });
    if (_harmony.needsBufferConsonant(word)) {
      return '${word}y$suffix';
    }
    return '${AzStemRules.beforeVowel(word)}$suffix';
  }

  String _applyLocative(String word) {
    if (word == 'o') return 'onda';
    final suffix = _harmony.selectSuffix(word, {
      VowelClass.hard: 'a',
      VowelClass.soft: 'ə',
    });
    return '${word}d$suffix';
  }

  String _applyAblative(String word) {
    if (word == 'o') return 'ondan';
    final suffix = _harmony.selectSuffix(word, {
      VowelClass.hard: 'an',
      VowelClass.soft: 'ən',
    });
    return '${word}d$suffix';
  }

  String _applyInstrumental(String word) {
    const pronouns = {
      'mən': 'mənimlə',
      'sən': 'səninlə',
      'o': 'onunla',
      'biz': 'bizimlə',
      'siz': 'sizinlə',
      'onlar': 'onlarla',
    };
    if (pronouns.containsKey(word)) return pronouns[word]!;
    final suffix = _harmony.selectSuffix(word, {
      VowelClass.hard: 'la',
      VowelClass.soft: 'lə',
    });
    if (_harmony.needsBufferConsonant(word)) {
      return '$word ilə';
    }
    return '$word$suffix';
  }
}
