/// Card entity representing an AAC communication card
class AacCard {
  final String id;
  final String categoryId;
  final String labelAz;
  final String? imageUri;
  final String? audioUri;
  final bool isHidden;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AacCard({
    required this.id,
    required this.categoryId,
    required this.labelAz,
    this.imageUri,
    this.audioUri,
    required this.isHidden,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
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
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AacCard(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      labelAz: labelAz ?? this.labelAz,
      imageUri: imageUri ?? this.imageUri,
      audioUri: audioUri ?? this.audioUri,
      isHidden: isHidden ?? this.isHidden,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
          sortOrder == other.sortOrder;

  @override
  int get hashCode =>
      id.hashCode ^
      categoryId.hashCode ^
      labelAz.hashCode ^
      imageUri.hashCode ^
      audioUri.hashCode ^
      isHidden.hashCode ^
      sortOrder.hashCode;

  @override
  String toString() =>
      'AacCard(id: $id, labelAz: $labelAz, categoryId: $categoryId, isHidden: $isHidden)';
}
