/// Category entity representing a group of AAC cards
class Category {
  final String id;
  final String nameAz;
  final int sortOrder;
  final bool isHidden;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Category({
    required this.id,
    required this.nameAz,
    required this.sortOrder,
    required this.isHidden,
    required this.createdAt,
    required this.updatedAt,
  });

  Category copyWith({
    String? id,
    String? nameAz,
    int? sortOrder,
    bool? isHidden,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Category(
      id: id ?? this.id,
      nameAz: nameAz ?? this.nameAz,
      sortOrder: sortOrder ?? this.sortOrder,
      isHidden: isHidden ?? this.isHidden,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          nameAz == other.nameAz &&
          sortOrder == other.sortOrder &&
          isHidden == other.isHidden;

  @override
  int get hashCode =>
      id.hashCode ^ nameAz.hashCode ^ sortOrder.hashCode ^ isHidden.hashCode;

  @override
  String toString() =>
      'Category(id: $id, nameAz: $nameAz, sortOrder: $sortOrder, isHidden: $isHidden)';
}
