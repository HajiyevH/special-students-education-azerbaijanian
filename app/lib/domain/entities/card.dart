import 'grammar_variation.dart';
import 'word_type.dart';

/// Card entity representing an AAC communication card
class AacCard {
  final String id;
  final String? categoryId;
  final String labelAz;
  final String? imageUri;
  final String? audioUri;
  final bool isHidden;
  final int sortOrder;
  final WordType wordType;
  final bool isCore;
  final DateTime createdAt;
  final DateTime updatedAt;
  final PriorityLevel priorityLevel;
  final GrammarRole grammarRole;
  final String? rootForm;

  const AacCard({
    required this.id,
    this.categoryId,
    required this.labelAz,
    this.imageUri,
    this.audioUri,
    required this.isHidden,
    required this.sortOrder,
    this.wordType = WordType.noun,
    this.isCore = false,
    required this.createdAt,
    required this.updatedAt,
    this.priorityLevel = PriorityLevel.level1,
    this.grammarRole = GrammarRole.directObject,
    this.rootForm,
  });

  /// Check if this card has audio available
  bool get hasAudio => audioUri != null && audioUri!.isNotEmpty;

  /// Check if this card has an image available
  bool get hasImage => imageUri != null && imageUri!.isNotEmpty;

  AacCard copyWith({
    String? id,
    String? categoryId,
    String? labelAz,
    String? imageUri,
    String? audioUri,
    bool? isHidden,
    int? sortOrder,
    WordType? wordType,
    bool? isCore,
    DateTime? createdAt,
    DateTime? updatedAt,
    PriorityLevel? priorityLevel,
    GrammarRole? grammarRole,
    String? rootForm,
  }) {
    return AacCard(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      labelAz: labelAz ?? this.labelAz,
      imageUri: imageUri ?? this.imageUri,
      audioUri: audioUri ?? this.audioUri,
      isHidden: isHidden ?? this.isHidden,
      sortOrder: sortOrder ?? this.sortOrder,
      wordType: wordType ?? this.wordType,
      isCore: isCore ?? this.isCore,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      priorityLevel: priorityLevel ?? this.priorityLevel,
      grammarRole: grammarRole ?? this.grammarRole,
      rootForm: rootForm ?? this.rootForm,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AacCard &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          categoryId == other.categoryId &&
          labelAz == other.labelAz &&
          imageUri == other.imageUri &&
          audioUri == other.audioUri &&
          isHidden == other.isHidden &&
          sortOrder == other.sortOrder &&
          wordType == other.wordType &&
          isCore == other.isCore &&
          priorityLevel == other.priorityLevel &&
          grammarRole == other.grammarRole &&
          rootForm == other.rootForm;

  @override
  int get hashCode =>
      id.hashCode ^
      categoryId.hashCode ^
      labelAz.hashCode ^
      imageUri.hashCode ^
      audioUri.hashCode ^
      isHidden.hashCode ^
      sortOrder.hashCode ^
      wordType.hashCode ^
      isCore.hashCode ^
      priorityLevel.hashCode ^
      grammarRole.hashCode ^
      rootForm.hashCode;

  @override
  String toString() =>
      'AacCard(id: $id, labelAz: $labelAz, categoryId: $categoryId, isCore: $isCore, wordType: $wordType, priorityLevel: $priorityLevel, grammarRole: $grammarRole)';
}
