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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _wordTypeMeta = const VerificationMeta(
    'wordType',
  );
  @override
  late final GeneratedColumn<String> wordType = GeneratedColumn<String>(
    'word_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('noun'),
  );
  static const VerificationMeta _isCoreMeta = const VerificationMeta('isCore');
  @override
  late final GeneratedColumn<bool> isCore = GeneratedColumn<bool>(
    'is_core',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_core" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _priorityLevelMeta = const VerificationMeta(
    'priorityLevel',
  );
  @override
  late final GeneratedColumn<String> priorityLevel = GeneratedColumn<String>(
    'priority_level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('level1'),
  );
  static const VerificationMeta _grammarRoleMeta = const VerificationMeta(
    'grammarRole',
  );
  @override
  late final GeneratedColumn<String> grammarRole = GeneratedColumn<String>(
    'grammar_role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('directObject'),
  );
  static const VerificationMeta _rootFormMeta = const VerificationMeta(
    'rootForm',
  );
  @override
  late final GeneratedColumn<String> rootForm = GeneratedColumn<String>(
    'root_form',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    wordType,
    isCore,
    priorityLevel,
    grammarRole,
    rootForm,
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
    if (data.containsKey('word_type')) {
      context.handle(
        _wordTypeMeta,
        wordType.isAcceptableOrUnknown(data['word_type']!, _wordTypeMeta),
      );
    }
    if (data.containsKey('is_core')) {
      context.handle(
        _isCoreMeta,
        isCore.isAcceptableOrUnknown(data['is_core']!, _isCoreMeta),
      );
    }
    if (data.containsKey('priority_level')) {
      context.handle(
        _priorityLevelMeta,
        priorityLevel.isAcceptableOrUnknown(
          data['priority_level']!,
          _priorityLevelMeta,
        ),
      );
    }
    if (data.containsKey('grammar_role')) {
      context.handle(
        _grammarRoleMeta,
        grammarRole.isAcceptableOrUnknown(
          data['grammar_role']!,
          _grammarRoleMeta,
        ),
      );
    }
    if (data.containsKey('root_form')) {
      context.handle(
        _rootFormMeta,
        rootForm.isAcceptableOrUnknown(data['root_form']!, _rootFormMeta),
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
      ),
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
      wordType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_type'],
      )!,
      isCore: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_core'],
      )!,
      priorityLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority_level'],
      )!,
      grammarRole: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grammar_role'],
      )!,
      rootForm: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}root_form'],
      ),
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

  /// Reference to parent category (nullable for core words)
  final String? categoryId;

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

  /// Word type for Fitzgerald Key color coding (noun, verb, adjective, etc.)
  final String wordType;

  /// Whether this is a core word (always visible, independent of categories)
  final bool isCore;

  /// Priority level for Crescendo vocabulary model (level1, level2, storage)
  final String priorityLevel;

  /// Grammar role in Azerbaijani SOV sentence structure
  final String grammarRole;

  /// Root form of the word (for grammar variation lookup)
  final String? rootForm;

  /// Creation timestamp (ISO 8601)
  final String createdAt;

  /// Last update timestamp (ISO 8601)
  final String updatedAt;
  const Card({
    required this.id,
    this.categoryId,
    required this.labelAz,
    this.imageUri,
    this.audioUri,
    required this.isHidden,
    required this.sortOrder,
    required this.wordType,
    required this.isCore,
    required this.priorityLevel,
    required this.grammarRole,
    this.rootForm,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    map['label_az'] = Variable<String>(labelAz);
    if (!nullToAbsent || imageUri != null) {
      map['image_uri'] = Variable<String>(imageUri);
    }
    if (!nullToAbsent || audioUri != null) {
      map['audio_uri'] = Variable<String>(audioUri);
    }
    map['is_hidden'] = Variable<bool>(isHidden);
    map['sort_order'] = Variable<int>(sortOrder);
    map['word_type'] = Variable<String>(wordType);
    map['is_core'] = Variable<bool>(isCore);
    map['priority_level'] = Variable<String>(priorityLevel);
    map['grammar_role'] = Variable<String>(grammarRole);
    if (!nullToAbsent || rootForm != null) {
      map['root_form'] = Variable<String>(rootForm);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  CardsCompanion toCompanion(bool nullToAbsent) {
    return CardsCompanion(
      id: Value(id),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      labelAz: Value(labelAz),
      imageUri: imageUri == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUri),
      audioUri: audioUri == null && nullToAbsent
          ? const Value.absent()
          : Value(audioUri),
      isHidden: Value(isHidden),
      sortOrder: Value(sortOrder),
      wordType: Value(wordType),
      isCore: Value(isCore),
      priorityLevel: Value(priorityLevel),
      grammarRole: Value(grammarRole),
      rootForm: rootForm == null && nullToAbsent
          ? const Value.absent()
          : Value(rootForm),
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
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      labelAz: serializer.fromJson<String>(json['labelAz']),
      imageUri: serializer.fromJson<String?>(json['imageUri']),
      audioUri: serializer.fromJson<String?>(json['audioUri']),
      isHidden: serializer.fromJson<bool>(json['isHidden']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      wordType: serializer.fromJson<String>(json['wordType']),
      isCore: serializer.fromJson<bool>(json['isCore']),
      priorityLevel: serializer.fromJson<String>(json['priorityLevel']),
      grammarRole: serializer.fromJson<String>(json['grammarRole']),
      rootForm: serializer.fromJson<String?>(json['rootForm']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'categoryId': serializer.toJson<String?>(categoryId),
      'labelAz': serializer.toJson<String>(labelAz),
      'imageUri': serializer.toJson<String?>(imageUri),
      'audioUri': serializer.toJson<String?>(audioUri),
      'isHidden': serializer.toJson<bool>(isHidden),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'wordType': serializer.toJson<String>(wordType),
      'isCore': serializer.toJson<bool>(isCore),
      'priorityLevel': serializer.toJson<String>(priorityLevel),
      'grammarRole': serializer.toJson<String>(grammarRole),
      'rootForm': serializer.toJson<String?>(rootForm),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  Card copyWith({
    String? id,
    Value<String?> categoryId = const Value.absent(),
    String? labelAz,
    Value<String?> imageUri = const Value.absent(),
    Value<String?> audioUri = const Value.absent(),
    bool? isHidden,
    int? sortOrder,
    String? wordType,
    bool? isCore,
    String? priorityLevel,
    String? grammarRole,
    Value<String?> rootForm = const Value.absent(),
    String? createdAt,
    String? updatedAt,
  }) => Card(
    id: id ?? this.id,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    labelAz: labelAz ?? this.labelAz,
    imageUri: imageUri.present ? imageUri.value : this.imageUri,
    audioUri: audioUri.present ? audioUri.value : this.audioUri,
    isHidden: isHidden ?? this.isHidden,
    sortOrder: sortOrder ?? this.sortOrder,
    wordType: wordType ?? this.wordType,
    isCore: isCore ?? this.isCore,
    priorityLevel: priorityLevel ?? this.priorityLevel,
    grammarRole: grammarRole ?? this.grammarRole,
    rootForm: rootForm.present ? rootForm.value : this.rootForm,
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
      wordType: data.wordType.present ? data.wordType.value : this.wordType,
      isCore: data.isCore.present ? data.isCore.value : this.isCore,
      priorityLevel: data.priorityLevel.present
          ? data.priorityLevel.value
          : this.priorityLevel,
      grammarRole: data.grammarRole.present
          ? data.grammarRole.value
          : this.grammarRole,
      rootForm: data.rootForm.present ? data.rootForm.value : this.rootForm,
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
          ..write('wordType: $wordType, ')
          ..write('isCore: $isCore, ')
          ..write('priorityLevel: $priorityLevel, ')
          ..write('grammarRole: $grammarRole, ')
          ..write('rootForm: $rootForm, ')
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
    wordType,
    isCore,
    priorityLevel,
    grammarRole,
    rootForm,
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
          other.wordType == this.wordType &&
          other.isCore == this.isCore &&
          other.priorityLevel == this.priorityLevel &&
          other.grammarRole == this.grammarRole &&
          other.rootForm == this.rootForm &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CardsCompanion extends UpdateCompanion<Card> {
  final Value<String> id;
  final Value<String?> categoryId;
  final Value<String> labelAz;
  final Value<String?> imageUri;
  final Value<String?> audioUri;
  final Value<bool> isHidden;
  final Value<int> sortOrder;
  final Value<String> wordType;
  final Value<bool> isCore;
  final Value<String> priorityLevel;
  final Value<String> grammarRole;
  final Value<String?> rootForm;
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
    this.wordType = const Value.absent(),
    this.isCore = const Value.absent(),
    this.priorityLevel = const Value.absent(),
    this.grammarRole = const Value.absent(),
    this.rootForm = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardsCompanion.insert({
    required String id,
    this.categoryId = const Value.absent(),
    required String labelAz,
    this.imageUri = const Value.absent(),
    this.audioUri = const Value.absent(),
    this.isHidden = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.wordType = const Value.absent(),
    this.isCore = const Value.absent(),
    this.priorityLevel = const Value.absent(),
    this.grammarRole = const Value.absent(),
    this.rootForm = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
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
    Expression<String>? wordType,
    Expression<bool>? isCore,
    Expression<String>? priorityLevel,
    Expression<String>? grammarRole,
    Expression<String>? rootForm,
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
      if (wordType != null) 'word_type': wordType,
      if (isCore != null) 'is_core': isCore,
      if (priorityLevel != null) 'priority_level': priorityLevel,
      if (grammarRole != null) 'grammar_role': grammarRole,
      if (rootForm != null) 'root_form': rootForm,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardsCompanion copyWith({
    Value<String>? id,
    Value<String?>? categoryId,
    Value<String>? labelAz,
    Value<String?>? imageUri,
    Value<String?>? audioUri,
    Value<bool>? isHidden,
    Value<int>? sortOrder,
    Value<String>? wordType,
    Value<bool>? isCore,
    Value<String>? priorityLevel,
    Value<String>? grammarRole,
    Value<String?>? rootForm,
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
      wordType: wordType ?? this.wordType,
      isCore: isCore ?? this.isCore,
      priorityLevel: priorityLevel ?? this.priorityLevel,
      grammarRole: grammarRole ?? this.grammarRole,
      rootForm: rootForm ?? this.rootForm,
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
    if (wordType.present) {
      map['word_type'] = Variable<String>(wordType.value);
    }
    if (isCore.present) {
      map['is_core'] = Variable<bool>(isCore.value);
    }
    if (priorityLevel.present) {
      map['priority_level'] = Variable<String>(priorityLevel.value);
    }
    if (grammarRole.present) {
      map['grammar_role'] = Variable<String>(grammarRole.value);
    }
    if (rootForm.present) {
      map['root_form'] = Variable<String>(rootForm.value);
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
          ..write('wordType: $wordType, ')
          ..write('isCore: $isCore, ')
          ..write('priorityLevel: $priorityLevel, ')
          ..write('grammarRole: $grammarRole, ')
          ..write('rootForm: $rootForm, ')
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
    defaultValue: const Constant('Ver'),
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
        defaultValue: const Constant('asset://audio/ver.wav'),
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

  /// Base phrase 1 text (İstəyirəm = I want)
  final String basePhrase1Text;

  /// Base phrase 1 audio URI
  final String basePhrase1AudioUri;

  /// Base phrase 2 text (Ver = Give)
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

class $GrammarVariationsTable extends GrammarVariations
    with TableInfo<$GrammarVariationsTable, GrammarVariation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GrammarVariationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<String> wordId = GeneratedColumn<String>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cards (id)',
    ),
  );
  static const VerificationMeta _formMeta = const VerificationMeta('form');
  @override
  late final GeneratedColumn<String> form = GeneratedColumn<String>(
    'form',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _grammarTypeMeta = const VerificationMeta(
    'grammarType',
  );
  @override
  late final GeneratedColumn<String> grammarType = GeneratedColumn<String>(
    'grammar_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    wordId,
    form,
    label,
    grammarType,
    audioUri,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'grammar_variations';
  @override
  VerificationContext validateIntegrity(
    Insertable<GrammarVariation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('form')) {
      context.handle(
        _formMeta,
        form.isAcceptableOrUnknown(data['form']!, _formMeta),
      );
    } else if (isInserting) {
      context.missing(_formMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('grammar_type')) {
      context.handle(
        _grammarTypeMeta,
        grammarType.isAcceptableOrUnknown(
          data['grammar_type']!,
          _grammarTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_grammarTypeMeta);
    }
    if (data.containsKey('audio_uri')) {
      context.handle(
        _audioUriMeta,
        audioUri.isAcceptableOrUnknown(data['audio_uri']!, _audioUriMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GrammarVariation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GrammarVariation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_id'],
      )!,
      form: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      grammarType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grammar_type'],
      )!,
      audioUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_uri'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $GrammarVariationsTable createAlias(String alias) {
    return $GrammarVariationsTable(attachedDatabase, alias);
  }
}

class GrammarVariation extends DataClass
    implements Insertable<GrammarVariation> {
  /// UUID primary key
  final String id;

  /// Reference to parent card
  final String wordId;

  /// The variation form, e.g., "getdi"
  final String form;

  /// Display label, e.g., "Keçmiş zaman"
  final String label;

  /// Grammar type: tense, case_, plural, possessive, person, negative, imperative
  final String grammarType;

  /// Audio URI (asset:// or file://)
  final String? audioUri;

  /// Sort order within variations for a word
  final int sortOrder;
  const GrammarVariation({
    required this.id,
    required this.wordId,
    required this.form,
    required this.label,
    required this.grammarType,
    this.audioUri,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['word_id'] = Variable<String>(wordId);
    map['form'] = Variable<String>(form);
    map['label'] = Variable<String>(label);
    map['grammar_type'] = Variable<String>(grammarType);
    if (!nullToAbsent || audioUri != null) {
      map['audio_uri'] = Variable<String>(audioUri);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  GrammarVariationsCompanion toCompanion(bool nullToAbsent) {
    return GrammarVariationsCompanion(
      id: Value(id),
      wordId: Value(wordId),
      form: Value(form),
      label: Value(label),
      grammarType: Value(grammarType),
      audioUri: audioUri == null && nullToAbsent
          ? const Value.absent()
          : Value(audioUri),
      sortOrder: Value(sortOrder),
    );
  }

  factory GrammarVariation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GrammarVariation(
      id: serializer.fromJson<String>(json['id']),
      wordId: serializer.fromJson<String>(json['wordId']),
      form: serializer.fromJson<String>(json['form']),
      label: serializer.fromJson<String>(json['label']),
      grammarType: serializer.fromJson<String>(json['grammarType']),
      audioUri: serializer.fromJson<String?>(json['audioUri']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'wordId': serializer.toJson<String>(wordId),
      'form': serializer.toJson<String>(form),
      'label': serializer.toJson<String>(label),
      'grammarType': serializer.toJson<String>(grammarType),
      'audioUri': serializer.toJson<String?>(audioUri),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  GrammarVariation copyWith({
    String? id,
    String? wordId,
    String? form,
    String? label,
    String? grammarType,
    Value<String?> audioUri = const Value.absent(),
    int? sortOrder,
  }) => GrammarVariation(
    id: id ?? this.id,
    wordId: wordId ?? this.wordId,
    form: form ?? this.form,
    label: label ?? this.label,
    grammarType: grammarType ?? this.grammarType,
    audioUri: audioUri.present ? audioUri.value : this.audioUri,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  GrammarVariation copyWithCompanion(GrammarVariationsCompanion data) {
    return GrammarVariation(
      id: data.id.present ? data.id.value : this.id,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      form: data.form.present ? data.form.value : this.form,
      label: data.label.present ? data.label.value : this.label,
      grammarType: data.grammarType.present
          ? data.grammarType.value
          : this.grammarType,
      audioUri: data.audioUri.present ? data.audioUri.value : this.audioUri,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GrammarVariation(')
          ..write('id: $id, ')
          ..write('wordId: $wordId, ')
          ..write('form: $form, ')
          ..write('label: $label, ')
          ..write('grammarType: $grammarType, ')
          ..write('audioUri: $audioUri, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, wordId, form, label, grammarType, audioUri, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GrammarVariation &&
          other.id == this.id &&
          other.wordId == this.wordId &&
          other.form == this.form &&
          other.label == this.label &&
          other.grammarType == this.grammarType &&
          other.audioUri == this.audioUri &&
          other.sortOrder == this.sortOrder);
}

class GrammarVariationsCompanion extends UpdateCompanion<GrammarVariation> {
  final Value<String> id;
  final Value<String> wordId;
  final Value<String> form;
  final Value<String> label;
  final Value<String> grammarType;
  final Value<String?> audioUri;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const GrammarVariationsCompanion({
    this.id = const Value.absent(),
    this.wordId = const Value.absent(),
    this.form = const Value.absent(),
    this.label = const Value.absent(),
    this.grammarType = const Value.absent(),
    this.audioUri = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GrammarVariationsCompanion.insert({
    required String id,
    required String wordId,
    required String form,
    required String label,
    required String grammarType,
    this.audioUri = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       wordId = Value(wordId),
       form = Value(form),
       label = Value(label),
       grammarType = Value(grammarType);
  static Insertable<GrammarVariation> custom({
    Expression<String>? id,
    Expression<String>? wordId,
    Expression<String>? form,
    Expression<String>? label,
    Expression<String>? grammarType,
    Expression<String>? audioUri,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (wordId != null) 'word_id': wordId,
      if (form != null) 'form': form,
      if (label != null) 'label': label,
      if (grammarType != null) 'grammar_type': grammarType,
      if (audioUri != null) 'audio_uri': audioUri,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GrammarVariationsCompanion copyWith({
    Value<String>? id,
    Value<String>? wordId,
    Value<String>? form,
    Value<String>? label,
    Value<String>? grammarType,
    Value<String?>? audioUri,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return GrammarVariationsCompanion(
      id: id ?? this.id,
      wordId: wordId ?? this.wordId,
      form: form ?? this.form,
      label: label ?? this.label,
      grammarType: grammarType ?? this.grammarType,
      audioUri: audioUri ?? this.audioUri,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (wordId.present) {
      map['word_id'] = Variable<String>(wordId.value);
    }
    if (form.present) {
      map['form'] = Variable<String>(form.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (grammarType.present) {
      map['grammar_type'] = Variable<String>(grammarType.value);
    }
    if (audioUri.present) {
      map['audio_uri'] = Variable<String>(audioUri.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GrammarVariationsCompanion(')
          ..write('id: $id, ')
          ..write('wordId: $wordId, ')
          ..write('form: $form, ')
          ..write('label: $label, ')
          ..write('grammarType: $grammarType, ')
          ..write('audioUri: $audioUri, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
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
  late final $GrammarVariationsTable grammarVariations =
      $GrammarVariationsTable(this);
  late final CategoryDao categoryDao = CategoryDao(this as AppDatabase);
  late final CardDao cardDao = CardDao(this as AppDatabase);
  late final SettingsDao settingsDao = SettingsDao(this as AppDatabase);
  late final GrammarVariationDao grammarVariationDao = GrammarVariationDao(
    this as AppDatabase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    categories,
    cards,
    appSettingsTable,
    grammarVariations,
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
      Value<String?> categoryId,
      required String labelAz,
      Value<String?> imageUri,
      Value<String?> audioUri,
      Value<bool> isHidden,
      Value<int> sortOrder,
      Value<String> wordType,
      Value<bool> isCore,
      Value<String> priorityLevel,
      Value<String> grammarRole,
      Value<String?> rootForm,
      required String createdAt,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$CardsTableUpdateCompanionBuilder =
    CardsCompanion Function({
      Value<String> id,
      Value<String?> categoryId,
      Value<String> labelAz,
      Value<String?> imageUri,
      Value<String?> audioUri,
      Value<bool> isHidden,
      Value<int> sortOrder,
      Value<String> wordType,
      Value<bool> isCore,
      Value<String> priorityLevel,
      Value<String> grammarRole,
      Value<String?> rootForm,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<int> rowid,
    });

final class $$CardsTableReferences
    extends BaseReferences<_$AppDatabase, $CardsTable, Card> {
  $$CardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) => db.categories
      .createAlias($_aliasNameGenerator(db.cards.categoryId, db.categories.id));

  $$CategoriesTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<String>('category_id');
    if ($_column == null) return null;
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

  static MultiTypedResultKey<$GrammarVariationsTable, List<GrammarVariation>>
  _grammarVariationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.grammarVariations,
        aliasName: $_aliasNameGenerator(
          db.cards.id,
          db.grammarVariations.wordId,
        ),
      );

  $$GrammarVariationsTableProcessedTableManager get grammarVariationsRefs {
    final manager = $$GrammarVariationsTableTableManager(
      $_db,
      $_db.grammarVariations,
    ).filter((f) => f.wordId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _grammarVariationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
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

  ColumnFilters<String> get wordType => $composableBuilder(
    column: $table.wordType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCore => $composableBuilder(
    column: $table.isCore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priorityLevel => $composableBuilder(
    column: $table.priorityLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grammarRole => $composableBuilder(
    column: $table.grammarRole,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rootForm => $composableBuilder(
    column: $table.rootForm,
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

  Expression<bool> grammarVariationsRefs(
    Expression<bool> Function($$GrammarVariationsTableFilterComposer f) f,
  ) {
    final $$GrammarVariationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.grammarVariations,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrammarVariationsTableFilterComposer(
            $db: $db,
            $table: $db.grammarVariations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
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

  ColumnOrderings<String> get wordType => $composableBuilder(
    column: $table.wordType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCore => $composableBuilder(
    column: $table.isCore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priorityLevel => $composableBuilder(
    column: $table.priorityLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grammarRole => $composableBuilder(
    column: $table.grammarRole,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rootForm => $composableBuilder(
    column: $table.rootForm,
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

  GeneratedColumn<String> get wordType =>
      $composableBuilder(column: $table.wordType, builder: (column) => column);

  GeneratedColumn<bool> get isCore =>
      $composableBuilder(column: $table.isCore, builder: (column) => column);

  GeneratedColumn<String> get priorityLevel => $composableBuilder(
    column: $table.priorityLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get grammarRole => $composableBuilder(
    column: $table.grammarRole,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rootForm =>
      $composableBuilder(column: $table.rootForm, builder: (column) => column);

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

  Expression<T> grammarVariationsRefs<T extends Object>(
    Expression<T> Function($$GrammarVariationsTableAnnotationComposer a) f,
  ) {
    final $$GrammarVariationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.grammarVariations,
          getReferencedColumn: (t) => t.wordId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$GrammarVariationsTableAnnotationComposer(
                $db: $db,
                $table: $db.grammarVariations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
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
          PrefetchHooks Function({bool categoryId, bool grammarVariationsRefs})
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
                Value<String?> categoryId = const Value.absent(),
                Value<String> labelAz = const Value.absent(),
                Value<String?> imageUri = const Value.absent(),
                Value<String?> audioUri = const Value.absent(),
                Value<bool> isHidden = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> wordType = const Value.absent(),
                Value<bool> isCore = const Value.absent(),
                Value<String> priorityLevel = const Value.absent(),
                Value<String> grammarRole = const Value.absent(),
                Value<String?> rootForm = const Value.absent(),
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
                wordType: wordType,
                isCore: isCore,
                priorityLevel: priorityLevel,
                grammarRole: grammarRole,
                rootForm: rootForm,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> categoryId = const Value.absent(),
                required String labelAz,
                Value<String?> imageUri = const Value.absent(),
                Value<String?> audioUri = const Value.absent(),
                Value<bool> isHidden = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> wordType = const Value.absent(),
                Value<bool> isCore = const Value.absent(),
                Value<String> priorityLevel = const Value.absent(),
                Value<String> grammarRole = const Value.absent(),
                Value<String?> rootForm = const Value.absent(),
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
                wordType: wordType,
                isCore: isCore,
                priorityLevel: priorityLevel,
                grammarRole: grammarRole,
                rootForm: rootForm,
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
          prefetchHooksCallback:
              ({categoryId = false, grammarVariationsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (grammarVariationsRefs) db.grammarVariations,
                  ],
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
                    return [
                      if (grammarVariationsRefs)
                        await $_getPrefetchedData<
                          Card,
                          $CardsTable,
                          GrammarVariation
                        >(
                          currentTable: table,
                          referencedTable: $$CardsTableReferences
                              ._grammarVariationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CardsTableReferences(
                                db,
                                table,
                                p0,
                              ).grammarVariationsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.wordId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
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
      PrefetchHooks Function({bool categoryId, bool grammarVariationsRefs})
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
typedef $$GrammarVariationsTableCreateCompanionBuilder =
    GrammarVariationsCompanion Function({
      required String id,
      required String wordId,
      required String form,
      required String label,
      required String grammarType,
      Value<String?> audioUri,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$GrammarVariationsTableUpdateCompanionBuilder =
    GrammarVariationsCompanion Function({
      Value<String> id,
      Value<String> wordId,
      Value<String> form,
      Value<String> label,
      Value<String> grammarType,
      Value<String?> audioUri,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$GrammarVariationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $GrammarVariationsTable,
          GrammarVariation
        > {
  $$GrammarVariationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CardsTable _wordIdTable(_$AppDatabase db) => db.cards.createAlias(
    $_aliasNameGenerator(db.grammarVariations.wordId, db.cards.id),
  );

  $$CardsTableProcessedTableManager get wordId {
    final $_column = $_itemColumn<String>('word_id')!;

    final manager = $$CardsTableTableManager(
      $_db,
      $_db.cards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_wordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GrammarVariationsTableFilterComposer
    extends Composer<_$AppDatabase, $GrammarVariationsTable> {
  $$GrammarVariationsTableFilterComposer({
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

  ColumnFilters<String> get form => $composableBuilder(
    column: $table.form,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grammarType => $composableBuilder(
    column: $table.grammarType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioUri => $composableBuilder(
    column: $table.audioUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$CardsTableFilterComposer get wordId {
    final $$CardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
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
    return composer;
  }
}

class $$GrammarVariationsTableOrderingComposer
    extends Composer<_$AppDatabase, $GrammarVariationsTable> {
  $$GrammarVariationsTableOrderingComposer({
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

  ColumnOrderings<String> get form => $composableBuilder(
    column: $table.form,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grammarType => $composableBuilder(
    column: $table.grammarType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioUri => $composableBuilder(
    column: $table.audioUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$CardsTableOrderingComposer get wordId {
    final $$CardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableOrderingComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GrammarVariationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GrammarVariationsTable> {
  $$GrammarVariationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get form =>
      $composableBuilder(column: $table.form, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get grammarType => $composableBuilder(
    column: $table.grammarType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioUri =>
      $composableBuilder(column: $table.audioUri, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$CardsTableAnnotationComposer get wordId {
    final $$CardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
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
    return composer;
  }
}

class $$GrammarVariationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GrammarVariationsTable,
          GrammarVariation,
          $$GrammarVariationsTableFilterComposer,
          $$GrammarVariationsTableOrderingComposer,
          $$GrammarVariationsTableAnnotationComposer,
          $$GrammarVariationsTableCreateCompanionBuilder,
          $$GrammarVariationsTableUpdateCompanionBuilder,
          (GrammarVariation, $$GrammarVariationsTableReferences),
          GrammarVariation,
          PrefetchHooks Function({bool wordId})
        > {
  $$GrammarVariationsTableTableManager(
    _$AppDatabase db,
    $GrammarVariationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GrammarVariationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GrammarVariationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GrammarVariationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> wordId = const Value.absent(),
                Value<String> form = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> grammarType = const Value.absent(),
                Value<String?> audioUri = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GrammarVariationsCompanion(
                id: id,
                wordId: wordId,
                form: form,
                label: label,
                grammarType: grammarType,
                audioUri: audioUri,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String wordId,
                required String form,
                required String label,
                required String grammarType,
                Value<String?> audioUri = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GrammarVariationsCompanion.insert(
                id: id,
                wordId: wordId,
                form: form,
                label: label,
                grammarType: grammarType,
                audioUri: audioUri,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$GrammarVariationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wordId = false}) {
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
                    if (wordId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.wordId,
                                referencedTable:
                                    $$GrammarVariationsTableReferences
                                        ._wordIdTable(db),
                                referencedColumn:
                                    $$GrammarVariationsTableReferences
                                        ._wordIdTable(db)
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

typedef $$GrammarVariationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GrammarVariationsTable,
      GrammarVariation,
      $$GrammarVariationsTableFilterComposer,
      $$GrammarVariationsTableOrderingComposer,
      $$GrammarVariationsTableAnnotationComposer,
      $$GrammarVariationsTableCreateCompanionBuilder,
      $$GrammarVariationsTableUpdateCompanionBuilder,
      (GrammarVariation, $$GrammarVariationsTableReferences),
      GrammarVariation,
      PrefetchHooks Function({bool wordId})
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
  $$GrammarVariationsTableTableManager get grammarVariations =>
      $$GrammarVariationsTableTableManager(_db, _db.grammarVariations);
}
