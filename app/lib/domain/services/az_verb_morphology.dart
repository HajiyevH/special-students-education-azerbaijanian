import 'az_predicate_agreement.dart';
import 'az_suffix_engine.dart';
import 'az_vowel_harmony.dart';

enum AzTense { present, past, future }

class AzVerbMorphology {
  final _suffix = AzSuffixEngine();
  final _harmony = AzVowelHarmony();

  static const knownRoots = {
    'istəyirəm': 'istəmək',
    'kömək et': 'kömək etmək',
    'dayan': 'dayanmaq',
    'get': 'getmək',
    'bitdi': 'bitmək',
    'bax': 'baxmaq',
    'gəl': 'gəlmək',
    'ver': 'vermək',
    'ye': 'yemək',
    'iç': 'içmək',
    'oyna': 'oynamaq',
    'danış': 'danışmaq',
    'yat': 'yatmaq',
  };

  String? resolveRoot(String label, String? root) {
    final candidate = AzPredicateAgreement.lower((root ?? '').trim());
    if (candidate.length > 3 &&
        (candidate.endsWith('maq') || candidate.endsWith('mək')))
      return candidate;
    return knownRoots[AzPredicateAgreement.lower(label.trim())];
  }

  String conjugate(
    String infinitive,
    AzTense tense,
    PersonType person, {
    bool negative = false,
  }) {
    final root = AzPredicateAgreement.lower(infinitive);
    final stem = root.substring(0, root.length - 3);
    if (tense == AzTense.present) {
      final space = stem.lastIndexOf(' ');
      final prefix = stem.substring(0, space + 1);
      final positive = _suffix.applyPersonSuffix(
        stem.substring(space + 1),
        person,
      );
      return '$prefix${negative ? _suffix.makeNegative(positive) : positive}';
    }
    final front = _harmony.classifyWord(stem) == VowelClass.soft;
    final negativeStem = negative ? '$stem${front ? 'mə' : 'ma'}' : stem;
    if (tense == AzTense.past) {
      final high = switch (_harmony.getLastVowel(negativeStem)) {
        'ö' || 'ü' => 'ü',
        'o' || 'u' => 'u',
        'e' || 'ə' || 'i' => 'i',
        _ => 'ı',
      };
      final ending = switch (person) {
        PersonType.men => 'm',
        PersonType.sen => 'n',
        PersonType.o => '',
        PersonType.biz => front ? 'k' : 'q',
        PersonType.siz => 'n${high}z',
        PersonType.onlar => front ? 'lər' : 'lar',
      };
      return '${negativeStem}d$high$ending';
    }
    final voiced = negative ? negativeStem : _voice(negativeStem);
    final buffer = _harmony.needsBufferConsonant(voiced) ? 'y' : '';
    final base = '$voiced$buffer${front ? 'əcək' : 'acaq'}';
    return switch (person) {
      PersonType.men =>
        '${base.substring(0, base.length - 1)}${front ? 'yəm' : 'ğam'}',
      PersonType.biz =>
        '${base.substring(0, base.length - 1)}${front ? 'yik' : 'ğıq'}',
      PersonType.sen => '$base${front ? 'sən' : 'san'}',
      PersonType.siz => '$base${front ? 'siniz' : 'sınız'}',
      PersonType.o => base,
      PersonType.onlar => '$base${front ? 'lər' : 'lar'}',
    };
  }

  String imperative(
    String infinitive, {
    bool plural = false,
    bool negative = false,
  }) {
    final stem = AzPredicateAgreement.lower(
      infinitive,
    ).substring(0, infinitive.length - 3);
    final front = _harmony.classifyWord(stem) == VowelClass.soft;
    final base = negative ? '$stem${front ? 'mə' : 'ma'}' : stem;
    if (!plural) return base;
    final voiced = negative ? base : _voice(base);
    final high = switch (_harmony.getLastVowel(voiced)) {
      'ö' || 'ü' => 'ü',
      'o' || 'u' => 'u',
      'e' || 'ə' || 'i' => 'i',
      _ => 'ı',
    };
    return '$voiced${_harmony.needsBufferConsonant(voiced) ? 'y' : ''}${high}n';
  }

  String _voice(String stem) {
    final space = stem.lastIndexOf(' ');
    final head = stem.substring(space + 1);
    return '${stem.substring(0, space + 1)}${const {'get': 'ged', 'et': 'ed'}[head] ?? head}';
  }
}
