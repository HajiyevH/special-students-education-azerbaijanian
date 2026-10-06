import 'az_predicate_agreement.dart';
import 'az_stem_rules.dart';
import 'az_suffix_engine.dart';
import 'az_vowel_harmony.dart';

class AzNounMorphology {
  final _suffix = AzSuffixEngine();
  final _harmony = AzVowelHarmony();
  // These labels already contain a third-person possessed compound head.
  static const compoundHeads = {
    'yataq otağı': 'yataq otaq',
    'oyun meydançası': 'oyun meydança',
  };
  static const pluralLabels = {
    'kubiklər': 'kubik',
    'karandaşlar': 'karandaş',
    'köpüklər': 'köpük',
  };

  String root(String label, String? root) => AzPredicateAgreement.lower(
    root ?? pluralLabels[AzPredicateAgreement.lower(label)] ?? label,
  );

  String plural(String word) {
    if (compoundHeads.containsKey(word))
      return possess(compoundHeads[word]!, PersonType.o, plural: true);
    return _suffix.makePlural(word);
  }

  String caseForm(
    String word,
    CaseType type, {
    bool thirdPersonPossessed = false,
  }) {
    if (type == CaseType.nominative) return word;
    if (compoundHeads.containsKey(word) || thirdPersonPossessed) {
      final front = _harmony.classifyWord(word) == VowelClass.soft;
      final high = _high(word);
      return switch (type) {
        CaseType.accusative => '${word}n$high',
        CaseType.dative => '${word}n${front ? 'ə' : 'a'}',
        CaseType.locative => '${word}n${front ? 'də' : 'da'}',
        CaseType.ablative => '${word}n${front ? 'dən' : 'dan'}',
        CaseType.genitive => '${word}n${high}n',
        CaseType.instrumental => '$word ilə',
        CaseType.nominative => word,
      };
    }
    return _suffix.applyCaseSuffix(word, type);
  }

  String possess(String word, PersonType person, {bool plural = false}) {
    word = compoundHeads[word] ?? word;
    if (plural) word = _suffix.makePlural(word);
    final high = _high(word);
    final front = _harmony.classifyWord(word) == VowelClass.soft;
    final vowel = _harmony.needsBufferConsonant(word);
    if (person == PersonType.onlar)
      return '${plural ? word : _suffix.makePlural(word)}${front ? 'i' : 'ı'}';
    final stem = word == 'su'
        ? 'suy'
        : vowel
        ? word
        : AzStemRules.beforeVowel(word);
    final suffix = switch (person) {
      PersonType.men => '${vowel && word != 'su' ? '' : high}m',
      PersonType.sen => '${vowel && word != 'su' ? '' : high}n',
      PersonType.o => '${vowel && word != 'su' ? 's' : ''}$high',
      PersonType.biz => '${vowel && word != 'su' ? '' : high}m${high}z',
      PersonType.siz => '${vowel && word != 'su' ? '' : high}n${high}z',
      PersonType.onlar => '',
    };
    return '$stem$suffix';
  }

  String _high(String word) => switch (_harmony.getLastVowel(word)) {
    'ö' || 'ü' => 'ü',
    'o' || 'u' => 'u',
    'e' || 'ə' || 'i' => 'i',
    _ => 'ı',
  };
}
