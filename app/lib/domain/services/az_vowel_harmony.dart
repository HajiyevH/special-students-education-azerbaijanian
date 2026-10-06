/// Azerbaijani vowel harmony engine.
///
/// Classifies words by their last vowel and selects correct suffix variants
/// according to Azerbaijani vowel harmony rules.

enum VowelClass { hard, soft }

enum SuffixType { general, possessive }

class AzVowelHarmony {
  static const _hardVowels = {'a', 'ı', 'o', 'u'};
  static const _softVowels = {'e', 'ə', 'i', 'ö', 'ü'};
  String _lower(String char) => char == 'I'
      ? 'ı'
      : char == 'İ'
      ? 'i'
      : char.toLowerCase();

  /// Returns true if [char] is a hard (back) vowel: a, ı, o, u.
  bool isHardVowel(String char) {
    return _hardVowels.contains(_lower(char));
  }

  /// Returns true if [char] is a soft (front) vowel: e, ə, i, ö, ü.
  bool isSoftVowel(String char) {
    return _softVowels.contains(_lower(char));
  }

  /// Returns true if [char] is any Azerbaijani vowel.
  bool isVowel(String char) {
    return isHardVowel(char) || isSoftVowel(char);
  }

  /// Finds the last vowel in [word], or null if none exists.
  String? getLastVowel(String word) {
    for (var i = word.length - 1; i >= 0; i--) {
      final char = _lower(word[i]);
      if (isVowel(char)) return char;
    }
    return null;
  }

  /// Classifies [word] as [VowelClass.hard] or [VowelClass.soft] based on
  /// its last vowel. Words with no vowels default to [VowelClass.hard].
  VowelClass classifyWord(String word) {
    final lastVowel = getLastVowel(word);
    if (lastVowel == null) return VowelClass.hard;
    return isHardVowel(lastVowel) ? VowelClass.hard : VowelClass.soft;
  }

  /// Selects the correct suffix variant for [word] from [variants].
  String selectSuffix(String word, Map<VowelClass, String> variants) {
    final vowelClass = classifyWord(word);
    return variants[vowelClass]!;
  }

  /// Returns true if [word] ends in a vowel, meaning a buffer consonant
  /// is needed before vowel-initial suffixes.
  bool needsBufferConsonant(String word) {
    if (word.isEmpty) return false;
    return isVowel(word[word.length - 1]);
  }

  /// Returns the appropriate buffer consonant for the given [type].
  /// Most suffixes use 'y'; possessive suffixes use 'n'.
  String getBufferConsonant(SuffixType type) {
    switch (type) {
      case SuffixType.possessive:
        return 'n';
      case SuffixType.general:
        return 'y';
    }
  }
}
