// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameAzMeta = const VerificationMeta('nameAz');
  @override
  late final GeneratedColumn<String> nameAz = GeneratedColumn<String>(
    'name_az',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isHiddenMeta = const VerificationMeta(
    'isHidden',
  );
  @override
  late final GeneratedColumn<bool> isHidden = GeneratedColumn<bool>(
    'is_hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_hidden" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nameAz,
    sortOrder,
    isHidden,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name_az')) {
      context.handle(
        _nameAzMeta,
        nameAz.isAcceptableOrUnknown(data['name_az']!, _nameAzMeta),
      );
    } else if (isInserting) {
      context.missing(_nameAzMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('is_hidden')) {
      context.handle(
        _isHiddenMeta,
        isHidden.isAcceptableOrUnknown(data['is_hidden']!, _isHiddenMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nameAz: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_az'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isHidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_hidden'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class Category extends DataClass implements Insertable<Category> {
  /// UUID primary key
  final String id;

  /// Category name in Azerbaijani
  final String nameAz;

  /// Sort order for display
  final int sortOrder;

  /// Whether this category is hidden from child mode
  final bool isHidden;

  /// Creation timestamp (ISO 8601)
  final String createdAt;

  /// Last update timestamp (ISO 8601)
  final String updatedAt;
  const Category({
    required this.id,
    required this.nameAz,
    required this.sortOrder,
    required this.isHidden,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name_az'] = Variable<String>(nameAz);
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_hidden'] = Variable<bool>(isHidden);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      nameAz: Value(nameAz),
      sortOrder: Value(sortOrder),
      isHidden: Value(isHidden),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<String>(json['id']),
      nameAz: serializer.fromJson<String>(json['nameAz']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isHidden: serializer.fromJson<bool>(json['isHidden']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nameAz': serializer.toJson<String>(nameAz),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isHidden': serializer.toJson<bool>(isHidden),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  Category copyWith({
    String? id,
    String? nameAz,
    int? sortOrder,
    bool? isHidden,
    String? createdAt,
    String? updatedAt,
  }) => Category(
    id: id ?? this.id,
    nameAz: nameAz ?? this.nameAz,
    sortOrder: sortOrder ?? this.sortOrder,
    isHidden: isHidden ?? this.isHidden,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      nameAz: data.nameAz.present ? data.nameAz.value : this.nameAz,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isHidden: data.isHidden.present ? data.isHidden.value : this.isHidden,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('nameAz: $nameAz, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isHidden: $isHidden, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, nameAz, sortOrder, isHidden, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == this.id &&
          other.nameAz == this.nameAz &&
          other.sortOrder == this.sortOrder &&
          other.isHidden == this.isHidden &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<String> id;
  final Value<String> nameAz;
  final Value<int> sortOrder;
  final Value<bool> isHidden;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.nameAz = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isHidden = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String nameAz,
    this.sortOrder = const Value.absent(),
    this.isHidden = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nameAz = Value(nameAz),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Category> custom({
    Expression<String>? id,
    Expression<String>? nameAz,
    Expression<int>? sortOrder,
    Expression<bool>? isHidden,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nameAz != null) 'name_az': nameAz,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isHidden != null) 'is_hidden': isHidden,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? nameAz,
    Value<int>? sortOrder,
    Value<bool>? isHidden,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      nameAz: nameAz ?? this.nameAz,
      sortOrder: sortOrder ?? this.sortOrder,
      isHidden: isHidden ?? this.isHidden,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nameAz.present) {
      map['name_az'] = Variable<String>(nameAz.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isHidden.present) {
      map['is_hidden'] = Variable<bool>(isHidden.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('nameAz: $nameAz, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isHidden: $isHidden, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CardsTable extends Cards with TableInfo<$CardsTable, Card> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id)',
    ),
  );
  static const VerificationMeta _labelAzMeta = const VerificationMeta(
    'labelAz',
  );
  @override
  late final GeneratedColumn<String> labelAz = GeneratedColumn<String>(
    'label_az',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageUriMeta = const VerificationMeta(
    'imageUri',
  );
  @override
  late final GeneratedColumn<String> imageUri = GeneratedColumn<String>(
    'image_uri',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioUriMeta = const VerificationMeta(
    'audioUri',
  );
  @override
  late final GeneratedColumn<String> audioUri = GeneratedColumn<String>(
    'audio_uri',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isHiddenMeta = const VerificationMeta(
    'isHidden',
  );
  @override
  late final GeneratedColumn<bool> isHidden = GeneratedColumn<bool>(
    'is_hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_hidden" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    categoryId,
    labelAz,
    imageUri,
    audioUri,
    isHidden,
    sortOrder,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<Card> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('label_az')) {
      context.handle(
        _labelAzMeta,
        labelAz.isAcceptableOrUnknown(data['label_az']!, _labelAzMeta),
      );
    } else if (isInserting) {
      context.missing(_labelAzMeta);
    }
    if (data.containsKey('image_uri')) {
      context.handle(
        _imageUriMeta,
        imageUri.isAcceptableOrUnknown(data['image_uri']!, _imageUriMeta),
      );
    }
    if (data.containsKey('audio_uri')) {
      context.handle(
        _audioUriMeta,
        audioUri.isAcceptableOrUnknown(data['audio_uri']!, _audioUriMeta),
      );
    }
    if (data.containsKey('is_hidden')) {
      context.handle(
        _isHiddenMeta,
        isHidden.isAcceptableOrUnknown(data['is_hidden']!, _isHiddenMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Card map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Card(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      labelAz: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label_az'],
      )!,
      imageUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_uri'],
      ),
      audioUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_uri'],
      ),
      isHidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_hidden'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CardsTable createAlias(String alias) {
    return $CardsTable(attachedDatabase, alias);
  }
}

class Card extends DataClass implements Insertable<Card> {
  /// UUID primary key
  final String id;

  /// Reference to parent category
  final String categoryId;

  /// Card label in Azerbaijani
  final String labelAz;

  /// Image URI (asset:// or file://)
  final String? imageUri;

  /// Audio URI (asset:// or file://)
  final String? audioUri;

  /// Whether this card is hidden from child mode
  final bool isHidden;

  /// Sort order within category
  final int sortOrder;

  /// Creation timestamp (ISO 8601)
  final String createdAt;

  /// Last update timestamp (ISO 8601)
  final String updatedAt;
  const Card({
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
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['category_id'] = Variable<String>(categoryId);
    map['label_az'] = Variable<String>(labelAz);
    if (!nullToAbsent || imageUri != null) {
      map['image_uri'] = Variable<String>(imageUri);
    }
    if (!nullToAbsent || audioUri != null) {
      map['audio_uri'] = Variable<String>(audioUri);
    }
    map['is_hidden'] = Variable<bool>(isHidden);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  CardsCompanion toCompanion(bool nullToAbsent) {
    return CardsCompanion(
      id: Value(id),
      categoryId: Value(categoryId),
      labelAz: Value(labelAz),
      imageUri: imageUri == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUri),
      audioUri: audioUri == null && nullToAbsent
          ? const Value.absent()
          : Value(audioUri),
      isHidden: Value(isHidden),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Card.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Card(
      id: serializer.fromJson<String>(json['id']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      labelAz: serializer.fromJson<String>(json['labelAz']),
      imageUri: serializer.fromJson<String?>(json['imageUri']),
      audioUri: serializer.fromJson<String?>(json['audioUri']),
      isHidden: serializer.fromJson<bool>(json['isHidden']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'categoryId': serializer.toJson<String>(categoryId),
      'labelAz': serializer.toJson<String>(labelAz),
      'imageUri': serializer.toJson<String?>(imageUri),
      'audioUri': serializer.toJson<String?>(audioUri),
      'isHidden': serializer.toJson<bool>(isHidden),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  Card copyWith({
    String? id,
    String? categoryId,
    String? labelAz,
    Value<String?> imageUri = const Value.absent(),
    Value<String?> audioUri = const Value.absent(),
    bool? isHidden,
    int? sortOrder,
    String? createdAt,
    String? updatedAt,
  }) => Card(
    id: id ?? this.id,
    categoryId: categoryId ?? this.categoryId,
    labelAz: labelAz ?? this.labelAz,
    imageUri: imageUri.present ? imageUri.value : this.imageUri,
    audioUri: audioUri.present ? audioUri.value : this.audioUri,
    isHidden: isHidden ?? this.isHidden,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Card copyWithCompanion(CardsCompanion data) {
    return Card(
      id: data.id.present ? data.id.value : this.id,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      labelAz: data.labelAz.present ? data.labelAz.value : this.labelAz,
      imageUri: data.imageUri.present ? data.imageUri.value : this.imageUri,
      audioUri: data.audioUri.present ? data.audioUri.value : this.audioUri,
      isHidden: data.isHidden.present ? data.isHidden.value : this.isHidden,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Card(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('labelAz: $labelAz, ')
          ..write('imageUri: $imageUri, ')
          ..write('audioUri: $audioUri, ')
          ..write('isHidden: $isHidden, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    categoryId,
    labelAz,
    imageUri,
    audioUri,
    isHidden,
    sortOrder,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Card &&
          other.id == this.id &&
          other.categoryId == this.categoryId &&
          other.labelAz == this.labelAz &&
          other.imageUri == this.imageUri &&
          other.audioUri == this.audioUri &&
          other.isHidden == this.isHidden &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CardsCompanion extends UpdateCompanion<Card> {
  final Value<String> id;
  final Value<String> categoryId;
  final Value<String> labelAz;
  final Value<String?> imageUri;
  final Value<String?> audioUri;
  final Value<bool> isHidden;
  final Value<int> sortOrder;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const CardsCompanion({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.labelAz = const Value.absent(),
    this.imageUri = const Value.absent(),
    this.audioUri = const Value.absent(),
    this.isHidden = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardsCompanion.insert({
    required String id,
    required String categoryId,
    required String labelAz,
    this.imageUri = const Value.absent(),
    this.audioUri = const Value.absent(),
    this.isHidden = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       categoryId = Value(categoryId),
       labelAz = Value(labelAz),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Card> custom({
    Expression<String>? id,
    Expression<String>? categoryId,
    Expression<String>? labelAz,
    Expression<String>? imageUri,
    Expression<String>? audioUri,
    Expression<bool>? isHidden,
    Expression<int>? sortOrder,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryId != null) 'category_id': categoryId,
      if (labelAz != null) 'label_az': labelAz,
      if (imageUri != null) 'image_uri': imageUri,
      if (audioUri != null) 'audio_uri': audioUri,
      if (isHidden != null) 'is_hidden': isHidden,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardsCompanion copyWith({
    Value<String>? id,
    Value<String>? categoryId,
    Value<String>? labelAz,
    Value<String?>? imageUri,
    Value<String?>? audioUri,
    Value<bool>? isHidden,
    Value<int>? sortOrder,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return CardsCompanion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      labelAz: labelAz ?? this.labelAz,
      imageUri: imageUri ?? this.imageUri,
      audioUri: audioUri ?? this.audioUri,
      isHidden: isHidden ?? this.isHidden,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (labelAz.present) {
      map['label_az'] = Variable<String>(labelAz.value);
    }
    if (imageUri.present) {
      map['image_uri'] = Variable<String>(imageUri.value);
    }
    if (audioUri.present) {
      map['audio_uri'] = Variable<String>(audioUri.value);
    }
    if (isHidden.present) {
      map['is_hidden'] = Variable<bool>(isHidden.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardsCompanion(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('labelAz: $labelAz, ')
          ..write('imageUri: $imageUri, ')
          ..write('audioUri: $audioUri, ')
          ..write('isHidden: $isHidden, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTableTable extends AppSettingsTable
    with TableInfo<$AppSettingsTableTable, AppSettingsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _gridSizeMeta = const VerificationMeta(
    'gridSize',
  );
  @override
  late final GeneratedColumn<int> gridSize = GeneratedColumn<int>(
    'grid_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _animationsEnabledMeta = const VerificationMeta(
    'animationsEnabled',
  );
  @override
  late final GeneratedColumn<bool> animationsEnabled = GeneratedColumn<bool>(
    'animations_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("animations_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _showLabelsMeta = const VerificationMeta(
    'showLabels',
  );
  @override
  late final GeneratedColumn<bool> showLabels = GeneratedColumn<bool>(
    'show_labels',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_labels" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _languageModeMeta = const VerificationMeta(
    'languageMode',
  );
  @override
  late final GeneratedColumn<String> languageMode = GeneratedColumn<String>(
    'language_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('az'),
  );
  static const VerificationMeta _basePhrase1TextMeta = const VerificationMeta(
    'basePhrase1Text',
  );
  @override
  late final GeneratedColumn<String> basePhrase1Text = GeneratedColumn<String>(
    'base_phrase1_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('İstəyirəm'),
  );
  static const VerificationMeta _basePhrase1AudioUriMeta =
      const VerificationMeta('basePhrase1AudioUri');
  @override
  late final GeneratedColumn<String> basePhrase1AudioUri =
      GeneratedColumn<String>(
        'base_phrase1_audio_uri',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('asset://audio/isteyirem.wav'),
      );
  static const VerificationMeta _basePhrase2TextMeta = const VerificationMeta(
    'basePhrase2Text',
  );
  @override
  late final GeneratedColumn<String> basePhrase2Text = GeneratedColumn<String>(
    'base_phrase2_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Mənə kömək et'),
  );
  static const VerificationMeta _basePhrase2AudioUriMeta =
      const VerificationMeta('basePhrase2AudioUri');
  @override
  late final GeneratedColumn<String> basePhrase2AudioUri =
      GeneratedColumn<String>(
        'base_phrase2_audio_uri',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('asset://audio/mene_komek_et.wav'),
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    gridSize,
    animationsEnabled,
    showLabels,
    languageMode,
    basePhrase1Text,
    basePhrase1AudioUri,
    basePhrase2Text,
    basePhrase2AudioUri,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('grid_size')) {
      context.handle(
        _gridSizeMeta,
        gridSize.isAcceptableOrUnknown(data['grid_size']!, _gridSizeMeta),
      );
    }
    if (data.containsKey('animations_enabled')) {
      context.handle(
        _animationsEnabledMeta,
        animationsEnabled.isAcceptableOrUnknown(
          data['animations_enabled']!,
          _animationsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('show_labels')) {
      context.handle(
        _showLabelsMeta,
        showLabels.isAcceptableOrUnknown(data['show_labels']!, _showLabelsMeta),
      );
    }
    if (data.containsKey('language_mode')) {
      context.handle(
        _languageModeMeta,
        languageMode.isAcceptableOrUnknown(
          data['language_mode']!,
          _languageModeMeta,
        ),
      );
    }
    if (data.containsKey('base_phrase1_text')) {
      context.handle(
        _basePhrase1TextMeta,
        basePhrase1Text.isAcceptableOrUnknown(
          data['base_phrase1_text']!,
          _basePhrase1TextMeta,
        ),
      );
    }
    if (data.containsKey('base_phrase1_audio_uri')) {
      context.handle(
        _basePhrase1AudioUriMeta,
        basePhrase1AudioUri.isAcceptableOrUnknown(
          data['base_phrase1_audio_uri']!,
          _basePhrase1AudioUriMeta,
        ),
      );
    }
    if (data.containsKey('base_phrase2_text')) {
      context.handle(
        _basePhrase2TextMeta,
        basePhrase2Text.isAcceptableOrUnknown(
          data['base_phrase2_text']!,
          _basePhrase2TextMeta,
        ),
      );
    }
    if (data.containsKey('base_phrase2_audio_uri')) {
      context.handle(
        _basePhrase2AudioUriMeta,
        basePhrase2AudioUri.isAcceptableOrUnknown(
          data['base_phrase2_audio_uri']!,
          _basePhrase2AudioUriMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettingsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      gridSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grid_size'],
      )!,
      animationsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}animations_enabled'],
      )!,
      showLabels: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_labels'],
      )!,
      languageMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_mode'],
      )!,
      basePhrase1Text: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_phrase1_text'],
      )!,
      basePhrase1AudioUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_phrase1_audio_uri'],
      )!,
      basePhrase2Text: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_phrase2_text'],
      )!,
      basePhrase2AudioUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_phrase2_audio_uri'],
      )!,
    );
  }

  @override
  $AppSettingsTableTable createAlias(String alias) {
    return $AppSettingsTableTable(attachedDatabase, alias);
  }
}

class AppSettingsTableData extends DataClass
    implements Insertable<AppSettingsTableData> {
  /// Auto-increment ID (always 1)
  final int id;

  /// Grid size for card display (2-6 columns)
  final int gridSize;

  /// Whether animations are enabled
  final bool animationsEnabled;

  /// Whether to show labels on cards
  final bool showLabels;

  /// Language mode (always 'az' for MVP)
  final String languageMode;

  /// Base phrase 1 text
  final String basePhrase1Text;

  /// Base phrase 1 audio URI
  final String basePhrase1AudioUri;

  /// Base phrase 2 text
  final String basePhrase2Text;

  /// Base phrase 2 audio URI
  final String basePhrase2AudioUri;
  const AppSettingsTableData({
    required this.id,
    required this.gridSize,
    required this.animationsEnabled,
    required this.showLabels,
    required this.languageMode,
    required this.basePhrase1Text,
    required this.basePhrase1AudioUri,
    required this.basePhrase2Text,
    required this.basePhrase2AudioUri,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['grid_size'] = Variable<int>(gridSize);
    map['animations_enabled'] = Variable<bool>(animationsEnabled);
    map['show_labels'] = Variable<bool>(showLabels);
    map['language_mode'] = Variable<String>(languageMode);
    map['base_phrase1_text'] = Variable<String>(basePhrase1Text);
    map['base_phrase1_audio_uri'] = Variable<String>(basePhrase1AudioUri);
    map['base_phrase2_text'] = Variable<String>(basePhrase2Text);
    map['base_phrase2_audio_uri'] = Variable<String>(basePhrase2AudioUri);
    return map;
  }

  AppSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsTableCompanion(
      id: Value(id),
      gridSize: Value(gridSize),
      animationsEnabled: Value(animationsEnabled),
      showLabels: Value(showLabels),
      languageMode: Value(languageMode),
      basePhrase1Text: Value(basePhrase1Text),
      basePhrase1AudioUri: Value(basePhrase1AudioUri),
      basePhrase2Text: Value(basePhrase2Text),
      basePhrase2AudioUri: Value(basePhrase2AudioUri),
    );
  }

  factory AppSettingsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsTableData(
      id: serializer.fromJson<int>(json['id']),
      gridSize: serializer.fromJson<int>(json['gridSize']),
      animationsEnabled: serializer.fromJson<bool>(json['animationsEnabled']),
      showLabels: serializer.fromJson<bool>(json['showLabels']),
      languageMode: serializer.fromJson<String>(json['languageMode']),
      basePhrase1Text: serializer.fromJson<String>(json['basePhrase1Text']),
      basePhrase1AudioUri: serializer.fromJson<String>(
        json['basePhrase1AudioUri'],
      ),
      basePhrase2Text: serializer.fromJson<String>(json['basePhrase2Text']),
      basePhrase2AudioUri: serializer.fromJson<String>(
        json['basePhrase2AudioUri'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'gridSize': serializer.toJson<int>(gridSize),
      'animationsEnabled': serializer.toJson<bool>(animationsEnabled),
      'showLabels': serializer.toJson<bool>(showLabels),
      'languageMode': serializer.toJson<String>(languageMode),
      'basePhrase1Text': serializer.toJson<String>(basePhrase1Text),
      'basePhrase1AudioUri': serializer.toJson<String>(basePhrase1AudioUri),
      'basePhrase2Text': serializer.toJson<String>(basePhrase2Text),
      'basePhrase2AudioUri': serializer.toJson<String>(basePhrase2AudioUri),
    };
  }

  AppSettingsTableData copyWith({
    int? id,
    int? gridSize,
    bool? animationsEnabled,
    bool? showLabels,
    String? languageMode,
    String? basePhrase1Text,
    String? basePhrase1AudioUri,
    String? basePhrase2Text,
    String? basePhrase2AudioUri,
  }) => AppSettingsTableData(
    id: id ?? this.id,
    gridSize: gridSize ?? this.gridSize,
    animationsEnabled: animationsEnabled ?? this.animationsEnabled,
    showLabels: showLabels ?? this.showLabels,
    languageMode: languageMode ?? this.languageMode,
    basePhrase1Text: basePhrase1Text ?? this.basePhrase1Text,
    basePhrase1AudioUri: basePhrase1AudioUri ?? this.basePhrase1AudioUri,
    basePhrase2Text: basePhrase2Text ?? this.basePhrase2Text,
    basePhrase2AudioUri: basePhrase2AudioUri ?? this.basePhrase2AudioUri,
  );
  AppSettingsTableData copyWithCompanion(AppSettingsTableCompanion data) {
    return AppSettingsTableData(
      id: data.id.present ? data.id.value : this.id,
      gridSize: data.gridSize.present ? data.gridSize.value : this.gridSize,
      animationsEnabled: data.animationsEnabled.present
          ? data.animationsEnabled.value
          : this.animationsEnabled,
      showLabels: data.showLabels.present
          ? data.showLabels.value
          : this.showLabels,
      languageMode: data.languageMode.present
          ? data.languageMode.value
          : this.languageMode,
      basePhrase1Text: data.basePhrase1Text.present
          ? data.basePhrase1Text.value
          : this.basePhrase1Text,
      basePhrase1AudioUri: data.basePhrase1AudioUri.present
          ? data.basePhrase1AudioUri.value
          : this.basePhrase1AudioUri,
      basePhrase2Text: data.basePhrase2Text.present
          ? data.basePhrase2Text.value
          : this.basePhrase2Text,
      basePhrase2AudioUri: data.basePhrase2AudioUri.present
          ? data.basePhrase2AudioUri.value
          : this.basePhrase2AudioUri,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableData(')
          ..write('id: $id, ')
          ..write('gridSize: $gridSize, ')
          ..write('animationsEnabled: $animationsEnabled, ')
          ..write('showLabels: $showLabels, ')
          ..write('languageMode: $languageMode, ')
          ..write('basePhrase1Text: $basePhrase1Text, ')
          ..write('basePhrase1AudioUri: $basePhrase1AudioUri, ')
          ..write('basePhrase2Text: $basePhrase2Text, ')
          ..write('basePhrase2AudioUri: $basePhrase2AudioUri')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    gridSize,
    animationsEnabled,
    showLabels,
    languageMode,
    basePhrase1Text,
    basePhrase1AudioUri,
    basePhrase2Text,
    basePhrase2AudioUri,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsTableData &&
          other.id == this.id &&
          other.gridSize == this.gridSize &&
          other.animationsEnabled == this.animationsEnabled &&
          other.showLabels == this.showLabels &&
          other.languageMode == this.languageMode &&
          other.basePhrase1Text == this.basePhrase1Text &&
          other.basePhrase1AudioUri == this.basePhrase1AudioUri &&
          other.basePhrase2Text == this.basePhrase2Text &&
          other.basePhrase2AudioUri == this.basePhrase2AudioUri);
}

class AppSettingsTableCompanion extends UpdateCompanion<AppSettingsTableData> {
  final Value<int> id;
  final Value<int> gridSize;
  final Value<bool> animationsEnabled;
  final Value<bool> showLabels;
  final Value<String> languageMode;
  final Value<String> basePhrase1Text;
  final Value<String> basePhrase1AudioUri;
  final Value<String> basePhrase2Text;
  final Value<String> basePhrase2AudioUri;
  const AppSettingsTableCompanion({
    this.id = const Value.absent(),
    this.gridSize = const Value.absent(),
    this.animationsEnabled = const Value.absent(),
    this.showLabels = const Value.absent(),
    this.languageMode = const Value.absent(),
    this.basePhrase1Text = const Value.absent(),
    this.basePhrase1AudioUri = const Value.absent(),
    this.basePhrase2Text = const Value.absent(),
    this.basePhrase2AudioUri = const Value.absent(),
  });
  AppSettingsTableCompanion.insert({
    this.id = const Value.absent(),
    this.gridSize = const Value.absent(),
    this.animationsEnabled = const Value.absent(),
    this.showLabels = const Value.absent(),
    this.languageMode = const Value.absent(),
    this.basePhrase1Text = const Value.absent(),
    this.basePhrase1AudioUri = const Value.absent(),
    this.basePhrase2Text = const Value.absent(),
    this.basePhrase2AudioUri = const Value.absent(),
  });
  static Insertable<AppSettingsTableData> custom({
    Expression<int>? id,
    Expression<int>? gridSize,
    Expression<bool>? animationsEnabled,
    Expression<bool>? showLabels,
    Expression<String>? languageMode,
    Expression<String>? basePhrase1Text,
    Expression<String>? basePhrase1AudioUri,
    Expression<String>? basePhrase2Text,
    Expression<String>? basePhrase2AudioUri,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (gridSize != null) 'grid_size': gridSize,
      if (animationsEnabled != null) 'animations_enabled': animationsEnabled,
      if (showLabels != null) 'show_labels': showLabels,
      if (languageMode != null) 'language_mode': languageMode,
      if (basePhrase1Text != null) 'base_phrase1_text': basePhrase1Text,
      if (basePhrase1AudioUri != null)
        'base_phrase1_audio_uri': basePhrase1AudioUri,
      if (basePhrase2Text != null) 'base_phrase2_text': basePhrase2Text,
      if (basePhrase2AudioUri != null)
        'base_phrase2_audio_uri': basePhrase2AudioUri,
    });
  }

  AppSettingsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? gridSize,
    Value<bool>? animationsEnabled,
    Value<bool>? showLabels,
    Value<String>? languageMode,
    Value<String>? basePhrase1Text,
    Value<String>? basePhrase1AudioUri,
    Value<String>? basePhrase2Text,
    Value<String>? basePhrase2AudioUri,
  }) {
    return AppSettingsTableCompanion(
      id: id ?? this.id,
      gridSize: gridSize ?? this.gridSize,
      animationsEnabled: animationsEnabled ?? this.animationsEnabled,
      showLabels: showLabels ?? this.showLabels,
      languageMode: languageMode ?? this.languageMode,
      basePhrase1Text: basePhrase1Text ?? this.basePhrase1Text,
      basePhrase1AudioUri: basePhrase1AudioUri ?? this.basePhrase1AudioUri,
      basePhrase2Text: basePhrase2Text ?? this.basePhrase2Text,
      basePhrase2AudioUri: basePhrase2AudioUri ?? this.basePhrase2AudioUri,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (gridSize.present) {
      map['grid_size'] = Variable<int>(gridSize.value);
    }
    if (animationsEnabled.present) {
      map['animations_enabled'] = Variable<bool>(animationsEnabled.value);
    }
    if (showLabels.present) {
      map['show_labels'] = Variable<bool>(showLabels.value);
    }
    if (languageMode.present) {
      map['language_mode'] = Variable<String>(languageMode.value);
    }
    if (basePhrase1Text.present) {
      map['base_phrase1_text'] = Variable<String>(basePhrase1Text.value);
    }
    if (basePhrase1AudioUri.present) {
      map['base_phrase1_audio_uri'] = Variable<String>(
        basePhrase1AudioUri.value,
      );
    }
    if (basePhrase2Text.present) {
      map['base_phrase2_text'] = Variable<String>(basePhrase2Text.value);
    }
    if (basePhrase2AudioUri.present) {
      map['base_phrase2_audio_uri'] = Variable<String>(
        basePhrase2AudioUri.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('gridSize: $gridSize, ')
          ..write('animationsEnabled: $animationsEnabled, ')
          ..write('showLabels: $showLabels, ')
          ..write('languageMode: $languageMode, ')
          ..write('basePhrase1Text: $basePhrase1Text, ')
          ..write('basePhrase1AudioUri: $basePhrase1AudioUri, ')
          ..write('basePhrase2Text: $basePhrase2Text, ')
          ..write('basePhrase2AudioUri: $basePhrase2AudioUri')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $CardsTable cards = $CardsTable(this);
  late final $AppSettingsTableTable appSettingsTable = $AppSettingsTableTable(
    this,
  );
  late final CategoryDao categoryDao = CategoryDao(this as AppDatabase);
  late final CardDao cardDao = CardDao(this as AppDatabase);
  late final SettingsDao settingsDao = SettingsDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    categories,
    cards,
    appSettingsTable,
  ];
}

typedef $$CategoriesTableCreateCompanionBuilder =
    CategoriesCompanion Function({
      required String id,
      required String nameAz,
      Value<int> sortOrder,
      Value<bool> isHidden,
      required String createdAt,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$CategoriesTableUpdateCompanionBuilder =
    CategoriesCompanion Function({
      Value<String> id,
      Value<String> nameAz,
      Value<int> sortOrder,
      Value<bool> isHidden,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<int> rowid,
    });

final class $$CategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriesTable, Category> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CardsTable, List<Card>> _cardsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cards,
    aliasName: $_aliasNameGenerator(db.categories.id, db.cards.categoryId),
  );

  $$CardsTableProcessedTableManager get cardsRefs {
    final manager = $$CardsTableTableManager(
      $_db,
      $_db.cards,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cardsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameAz => $composableBuilder(
    column: $table.nameAz,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isHidden => $composableBuilder(
    column: $table.isHidden,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> cardsRefs(
    Expression<bool> Function($$CardsTableFilterComposer f) f,
  ) {
    final $$CardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableFilterComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameAz => $composableBuilder(
    column: $table.nameAz,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isHidden => $composableBuilder(
    column: $table.isHidden,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nameAz =>
      $composableBuilder(column: $table.nameAz, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isHidden =>
      $composableBuilder(column: $table.isHidden, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> cardsRefs<T extends Object>(
    Expression<T> Function($$CardsTableAnnotationComposer a) f,
  ) {
    final $$CardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableAnnotationComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          Category,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Category, $$CategoriesTableReferences),
          Category,
          PrefetchHooks Function({bool cardsRefs})
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nameAz = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isHidden = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                nameAz: nameAz,
                sortOrder: sortOrder,
                isHidden: isHidden,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nameAz,
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isHidden = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                nameAz: nameAz,
                sortOrder: sortOrder,
                isHidden: isHidden,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cardsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (cardsRefs) db.cards],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (cardsRefs)
                    await $_getPrefetchedData<Category, $CategoriesTable, Card>(
                      currentTable: table,
                      referencedTable: $$CategoriesTableReferences
                          ._cardsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CategoriesTableReferences(db, table, p0).cardsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.categoryId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      Category,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Category, $$CategoriesTableReferences),
      Category,
      PrefetchHooks Function({bool cardsRefs})
    >;
typedef $$CardsTableCreateCompanionBuilder =
    CardsCompanion Function({
      required String id,
      required String categoryId,
      required String labelAz,
      Value<String?> imageUri,
      Value<String?> audioUri,
      Value<bool> isHidden,
      Value<int> sortOrder,
      required String createdAt,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$CardsTableUpdateCompanionBuilder =
    CardsCompanion Function({
      Value<String> id,
      Value<String> categoryId,
      Value<String> labelAz,
      Value<String?> imageUri,
      Value<String?> audioUri,
      Value<bool> isHidden,
      Value<int> sortOrder,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<int> rowid,
    });

final class $$CardsTableReferences
    extends BaseReferences<_$AppDatabase, $CardsTable, Card> {
  $$CardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) => db.categories
      .createAlias($_aliasNameGenerator(db.cards.categoryId, db.categories.id));

  $$CategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<String>('category_id')!;

    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CardsTableFilterComposer extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get labelAz => $composableBuilder(
    column: $table.labelAz,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUri => $composableBuilder(
    column: $table.imageUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioUri => $composableBuilder(
    column: $table.audioUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isHidden => $composableBuilder(
    column: $table.isHidden,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CardsTableOrderingComposer
    extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get labelAz => $composableBuilder(
    column: $table.labelAz,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUri => $composableBuilder(
    column: $table.imageUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioUri => $composableBuilder(
    column: $table.audioUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isHidden => $composableBuilder(
    column: $table.isHidden,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get labelAz =>
      $composableBuilder(column: $table.labelAz, builder: (column) => column);

  GeneratedColumn<String> get imageUri =>
      $composableBuilder(column: $table.imageUri, builder: (column) => column);

  GeneratedColumn<String> get audioUri =>
      $composableBuilder(column: $table.audioUri, builder: (column) => column);

  GeneratedColumn<bool> get isHidden =>
      $composableBuilder(column: $table.isHidden, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardsTable,
          Card,
          $$CardsTableFilterComposer,
          $$CardsTableOrderingComposer,
          $$CardsTableAnnotationComposer,
          $$CardsTableCreateCompanionBuilder,
          $$CardsTableUpdateCompanionBuilder,
          (Card, $$CardsTableReferences),
          Card,
          PrefetchHooks Function({bool categoryId})
        > {
  $$CardsTableTableManager(_$AppDatabase db, $CardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> labelAz = const Value.absent(),
                Value<String?> imageUri = const Value.absent(),
                Value<String?> audioUri = const Value.absent(),
                Value<bool> isHidden = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardsCompanion(
                id: id,
                categoryId: categoryId,
                labelAz: labelAz,
                imageUri: imageUri,
                audioUri: audioUri,
                isHidden: isHidden,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String categoryId,
                required String labelAz,
                Value<String?> imageUri = const Value.absent(),
                Value<String?> audioUri = const Value.absent(),
                Value<bool> isHidden = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CardsCompanion.insert(
                id: id,
                categoryId: categoryId,
                labelAz: labelAz,
                imageUri: imageUri,
                audioUri: audioUri,
                isHidden: isHidden,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$CardsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({categoryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (categoryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.categoryId,
                                referencedTable: $$CardsTableReferences
                                    ._categoryIdTable(db),
                                referencedColumn: $$CardsTableReferences
                                    ._categoryIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardsTable,
      Card,
      $$CardsTableFilterComposer,
      $$CardsTableOrderingComposer,
      $$CardsTableAnnotationComposer,
      $$CardsTableCreateCompanionBuilder,
      $$CardsTableUpdateCompanionBuilder,
      (Card, $$CardsTableReferences),
      Card,
      PrefetchHooks Function({bool categoryId})
    >;
typedef $$AppSettingsTableTableCreateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<int> id,
      Value<int> gridSize,
      Value<bool> animationsEnabled,
      Value<bool> showLabels,
      Value<String> languageMode,
      Value<String> basePhrase1Text,
      Value<String> basePhrase1AudioUri,
      Value<String> basePhrase2Text,
      Value<String> basePhrase2AudioUri,
    });
typedef $$AppSettingsTableTableUpdateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<int> id,
      Value<int> gridSize,
      Value<bool> animationsEnabled,
      Value<bool> showLabels,
      Value<String> languageMode,
      Value<String> basePhrase1Text,
      Value<String> basePhrase1AudioUri,
      Value<String> basePhrase2Text,
      Value<String> basePhrase2AudioUri,
    });

class $$AppSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gridSize => $composableBuilder(
    column: $table.gridSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get animationsEnabled => $composableBuilder(
    column: $table.animationsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showLabels => $composableBuilder(
    column: $table.showLabels,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languageMode => $composableBuilder(
    column: $table.languageMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get basePhrase1Text => $composableBuilder(
    column: $table.basePhrase1Text,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get basePhrase1AudioUri => $composableBuilder(
    column: $table.basePhrase1AudioUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get basePhrase2Text => $composableBuilder(
    column: $table.basePhrase2Text,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get basePhrase2AudioUri => $composableBuilder(
    column: $table.basePhrase2AudioUri,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gridSize => $composableBuilder(
    column: $table.gridSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get animationsEnabled => $composableBuilder(
    column: $table.animationsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showLabels => $composableBuilder(
    column: $table.showLabels,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languageMode => $composableBuilder(
    column: $table.languageMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get basePhrase1Text => $composableBuilder(
    column: $table.basePhrase1Text,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get basePhrase1AudioUri => $composableBuilder(
    column: $table.basePhrase1AudioUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get basePhrase2Text => $composableBuilder(
    column: $table.basePhrase2Text,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get basePhrase2AudioUri => $composableBuilder(
    column: $table.basePhrase2AudioUri,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get gridSize =>
      $composableBuilder(column: $table.gridSize, builder: (column) => column);

  GeneratedColumn<bool> get animationsEnabled => $composableBuilder(
    column: $table.animationsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showLabels => $composableBuilder(
    column: $table.showLabels,
    builder: (column) => column,
  );

  GeneratedColumn<String> get languageMode => $composableBuilder(
    column: $table.languageMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get basePhrase1Text => $composableBuilder(
    column: $table.basePhrase1Text,
    builder: (column) => column,
  );

  GeneratedColumn<String> get basePhrase1AudioUri => $composableBuilder(
    column: $table.basePhrase1AudioUri,
    builder: (column) => column,
  );

  GeneratedColumn<String> get basePhrase2Text => $composableBuilder(
    column: $table.basePhrase2Text,
    builder: (column) => column,
  );

  GeneratedColumn<String> get basePhrase2AudioUri => $composableBuilder(
    column: $table.basePhrase2AudioUri,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTableTable,
          AppSettingsTableData,
          $$AppSettingsTableTableFilterComposer,
          $$AppSettingsTableTableOrderingComposer,
          $$AppSettingsTableTableAnnotationComposer,
          $$AppSettingsTableTableCreateCompanionBuilder,
          $$AppSettingsTableTableUpdateCompanionBuilder,
          (
            AppSettingsTableData,
            BaseReferences<
              _$AppDatabase,
              $AppSettingsTableTable,
              AppSettingsTableData
            >,
          ),
          AppSettingsTableData,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableTableManager(
    _$AppDatabase db,
    $AppSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> gridSize = const Value.absent(),
                Value<bool> animationsEnabled = const Value.absent(),
                Value<bool> showLabels = const Value.absent(),
                Value<String> languageMode = const Value.absent(),
                Value<String> basePhrase1Text = const Value.absent(),
                Value<String> basePhrase1AudioUri = const Value.absent(),
                Value<String> basePhrase2Text = const Value.absent(),
                Value<String> basePhrase2AudioUri = const Value.absent(),
              }) => AppSettingsTableCompanion(
                id: id,
                gridSize: gridSize,
                animationsEnabled: animationsEnabled,
                showLabels: showLabels,
                languageMode: languageMode,
                basePhrase1Text: basePhrase1Text,
                basePhrase1AudioUri: basePhrase1AudioUri,
                basePhrase2Text: basePhrase2Text,
                basePhrase2AudioUri: basePhrase2AudioUri,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> gridSize = const Value.absent(),
                Value<bool> animationsEnabled = const Value.absent(),
                Value<bool> showLabels = const Value.absent(),
                Value<String> languageMode = const Value.absent(),
                Value<String> basePhrase1Text = const Value.absent(),
                Value<String> basePhrase1AudioUri = const Value.absent(),
                Value<String> basePhrase2Text = const Value.absent(),
                Value<String> basePhrase2AudioUri = const Value.absent(),
              }) => AppSettingsTableCompanion.insert(
                id: id,
                gridSize: gridSize,
                animationsEnabled: animationsEnabled,
                showLabels: showLabels,
                languageMode: languageMode,
                basePhrase1Text: basePhrase1Text,
                basePhrase1AudioUri: basePhrase1AudioUri,
                basePhrase2Text: basePhrase2Text,
                basePhrase2AudioUri: basePhrase2AudioUri,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTableTable,
      AppSettingsTableData,
      $$AppSettingsTableTableFilterComposer,
      $$AppSettingsTableTableOrderingComposer,
      $$AppSettingsTableTableAnnotationComposer,
      $$AppSettingsTableTableCreateCompanionBuilder,
      $$AppSettingsTableTableUpdateCompanionBuilder,
      (
        AppSettingsTableData,
        BaseReferences<
          _$AppDatabase,
          $AppSettingsTableTable,
          AppSettingsTableData
        >,
      ),
      AppSettingsTableData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$CardsTableTableManager get cards =>
      $$CardsTableTableManager(_db, _db.cards);
  $$AppSettingsTableTableTableManager get appSettingsTable =>
      $$AppSettingsTableTableTableManager(_db, _db.appSettingsTable);
}
