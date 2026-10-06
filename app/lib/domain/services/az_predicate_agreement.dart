import 'az_vowel_harmony.dart';
import 'az_stem_rules.dart';

/// Present nominal-predicate endings in standard Azerbaijani.
/// The caller decides whether an adjective is a predicate or a noun modifier.
class AzPredicateAgreement {
  final _harmony = AzVowelHarmony();
  static const pronouns = ['mən', 'sən', 'o', 'biz', 'siz', 'onlar'];

  String? agree(String root, String subject) {
    subject = lower(subject.trim());
    if (!pronouns.contains(subject) || root.trim().isEmpty) return null;
    root = lower(root.trim());
    // Degree/quantity cards are not personal states, even when legacy data
    // labels them as adjectives. Do not produce forms such as "daha çoxam".
    if (const {'daha', 'çox', 'daha çox'}.contains(root)) return null;
    final front = _harmony.classifyWord(root) == VowelClass.soft;
    final high = switch (_harmony.getLastVowel(root)) {
      'i' || 'e' || 'ə' => 'i',
      'ö' || 'ü' => 'ü',
      'o' || 'u' => 'u',
      _ => 'ı',
    };
    final vowelFinal = _harmony.needsBufferConsonant(root);
    var stem = root;
    // Known starter-vocabulary stem alternations before vowel-initial endings.
    if (subject == 'mən' || subject == 'biz') {
      stem = AzStemRules.beforeVowel(root);
    }
    final suffix = switch (subject) {
      'mən' => '${vowelFinal ? 'y' : ''}${front ? 'əm' : 'am'}',
      'sən' => front ? 'sən' : 'san',
      'o' => 'd${high}r',
      'biz' => '${vowelFinal ? 'y' : ''}$high${front ? 'k' : 'q'}',
      'siz' => 's${high}n${high}z',
      'onlar' => 'd${high}r${front ? 'lər' : 'lar'}',
      _ => '',
    };
    return '$stem$suffix';
  }

  static String lower(String text) =>
      text.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();
}
