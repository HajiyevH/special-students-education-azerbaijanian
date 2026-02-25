/// Grammatical variation types for Azerbaijani word forms
enum GrammarType {
  tense, // Verb tenses (present, past, future)
  case_, // Noun cases (accusative, dative, locative, ablative)
  plural, // Plural forms
  possessive, // Possessive suffixes
  person, // Person agreement (mən→-am, sən→-san)
  negative, // Negative form
  imperative, // Command form
}

/// Priority level for vocabulary items in the Crescendo model
enum PriorityLevel {
  level1, // High priority - always visible
  level2, // Behind "More" button
  storage, // In storage cabinet, admin-accessible only
}

/// Grammar role of a word in Azerbaijani SOV sentence structure
enum GrammarRole {
  subject, // Mən, Sən, O (who is doing it)
  directObject, // Alma, Su (what - accusative target)
  indirectObject, // Mənə (to whom - dative target)
  verb, // İstəyirəm, Gedirəm (action)
  modifier, // Böyük, Kiçik (adjective before noun)
  adverb, // Tez, Sabah (time/manner)
  question, // Nə, Kim, Harada
  negation, // Deyil, Yox
  social, // Salam, Sağol (greetings)
}

/// Represents a grammatical variation of a word
/// (e.g., verb tenses: gedir/getdi/gedəcək, noun cases: alma/almanı/almaya)
class GrammarVariation {
  final String id;
  final String wordId;
  final String form;
  final String label;
  final GrammarType type;
  final String? audioUri;
  final int sortOrder;

  const GrammarVariation({
    required this.id,
    required this.wordId,
    required this.form,
    required this.label,
    required this.type,
    this.audioUri,
    this.sortOrder = 0,
  });

  GrammarVariation copyWith({
    String? id,
    String? wordId,
    String? form,
    String? label,
    GrammarType? type,
    String? audioUri,
    int? sortOrder,
  }) {
    return GrammarVariation(
      id: id ?? this.id,
      wordId: wordId ?? this.wordId,
      form: form ?? this.form,
      label: label ?? this.label,
      type: type ?? this.type,
      audioUri: audioUri ?? this.audioUri,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GrammarVariation &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          wordId == other.wordId &&
          form == other.form &&
          label == other.label &&
          type == other.type &&
          audioUri == other.audioUri &&
          sortOrder == other.sortOrder;

  @override
  int get hashCode =>
      id.hashCode ^
      wordId.hashCode ^
      form.hashCode ^
      label.hashCode ^
      type.hashCode ^
      audioUri.hashCode ^
      sortOrder.hashCode;

  @override
  String toString() =>
      'GrammarVariation(id: $id, wordId: $wordId, form: $form, label: $label, type: $type)';
}

extension GrammarRoleParser on GrammarRole {
  static GrammarRole fromString(String? value) {
    if (value == null || value.isEmpty) return GrammarRole.directObject;
    return GrammarRole.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => GrammarRole.directObject,
    );
  }
}

extension PriorityLevelParser on PriorityLevel {
  static PriorityLevel fromString(String? value) {
    if (value == null || value.isEmpty) return PriorityLevel.level1;
    return PriorityLevel.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => PriorityLevel.level1,
    );
  }
}
