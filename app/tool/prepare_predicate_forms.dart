import 'dart:convert';
import 'dart:io';
import '../lib/domain/services/az_predicate_agreement.dart';

// Run from app/: dart run tool/prepare_predicate_forms.dart
// Prepare whole-word audio jobs using the SAME rules as the runtime engine.
void main() {
  final file = File('assets/data/seed.json');
  final seed = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  final variations = seed['grammar_variations'] as List<dynamic>;
  final agreement = AzPredicateAgreement();
  for (final card in seed['cards'] as List<dynamic>) {
    if (card['word_type'] != 'adjective' || card['grammar_role'] != 'modifier')
      continue;
    for (var i = 0; i < AzPredicateAgreement.pronouns.length; i++) {
      final id = '${card['id']}-predicate-$i';
      final form = agreement.agree(
        (card['root_form'] ?? card['label_az']) as String,
        AzPredicateAgreement.pronouns[i],
      );
      if (form == null) {
        variations.removeWhere((v) => v['id'] == id);
        continue;
      }
      final existing = variations.where((v) => v['id'] == id).firstOrNull;
      if (existing != null) {
        if (existing['form'] != form) {
          existing['form'] = form;
          existing['audio_uri'] = null;
        }
        continue;
      }
      variations.add({
        'id': id,
        'word_id': card['id'],
        'form': form,
        'label': AzPredicateAgreement.pronouns[i],
        'grammar_type': 'person',
        'audio_uri': null,
        'sort_order': i,
      });
    }
  }
  final content = '${const JsonEncoder.withIndent('  ').convert(seed)}\n';
  file.writeAsStringSync(content);
  File('../data/seed.json').writeAsStringSync(content);
  print(
    'Prepared predicate forms. Generate/review audio with the ElevenLabs tool.',
  );
}
