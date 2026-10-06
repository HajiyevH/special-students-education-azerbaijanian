/// Reviewed lexical alternations. Loanwords such as park/pazl/kompot do not
/// undergo Turkish-style blanket consonant changes.
class AzStemRules {
  static String beforeVowel(String word) {
    const stems = {
      'böyük': 'böyüy',
      'kiçik': 'kiçiy',
      'soyuq': 'soyuğ',
      'qatıq': 'qatığ',
      'gəlincik': 'gəlinciy',
      'köpük': 'köpüy',
      'otaq': 'otağ',
      'uşaq': 'uşağ',
      'ayaq': 'ayağ',
    };
    final space = word.lastIndexOf(' ');
    final head = word.substring(space + 1);
    return '${word.substring(0, space + 1)}${stems[head] ?? head}';
  }
}
