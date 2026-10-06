import 'dart:convert';
import 'dart:io';
import '../lib/domain/services/az_word_forms.dart';
import '../lib/domain/services/az_noun_morphology.dart';
import '../lib/domain/services/az_verb_morphology.dart';
import '../lib/domain/services/az_predicate_agreement.dart';

/// Run from app/. Preparing forms uses no network or voice credits.
void main() {
  final file = File('assets/data/seed.json');
  final seed = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  final existing = (seed['grammar_variations'] as List<dynamic>)
      .cast<Map<String, dynamic>>();
  final forms = AzWordForms();
  final updated = <Map<String, dynamic>>[
    ...existing.where((v) => !(v['id'] as String).contains('-auto-')),
  ];
  for (final item in seed['cards'] as List<dynamic>) {
    final card = item as Map<String, dynamic>;
    final id = card['id'] as String;
    final label = card['label_az'] as String;
    final type = card['word_type'] as String;
    if (type == 'verb')
      card['root_form'] = AzVerbMorphology().resolveRoot(
        label,
        card['root_form'] as String?,
      );
    if (type == 'noun' &&
        AzNounMorphology.pluralLabels.containsKey(label.toLowerCase()))
      card['root_form'] = AzNounMorphology.pluralLabels[label.toLowerCase()];
    final generated = forms.generate(
      id: id,
      label: label,
      wordType: type,
      rootForm: card['root_form'] as String?,
    );
    for (final form in generated) {
      if (updated.any(
        (v) =>
            v['word_id'] == id &&
            v['form'] == form.form &&
            v['grammar_type'] == form.type.name,
      ))
        continue;
      final old = existing
          .where((v) => v['word_id'] == id && v['form'] == form.form)
          .firstOrNull;
      final baseAudio = AzPredicateAgreement.lower(label) == form.form
          ? card['audio_uri']
          : null;
      updated.add({
        'id': form.id,
        'word_id': id,
        'form': form.form,
        'label': form.label,
        'grammar_type': form.type.name,
        'audio_uri': old?['audio_uri'] ?? baseAudio,
        'sort_order': form.sortOrder,
      });
    }
  }
  seed['grammar_variations'] = updated;
  final content = '${const JsonEncoder.withIndent('  ').convert(seed)}\n';
  file.writeAsStringSync(content);
  File('../data/seed.json').writeAsStringSync(content);
  stdout.writeln(
    'Prepared ${updated.length} forms. No audio generated or credits used.',
  );
}
