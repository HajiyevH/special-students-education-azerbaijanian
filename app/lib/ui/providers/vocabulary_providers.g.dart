// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vocabulary_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$coreWordsL1Hash() => r'ae417ff1f8135f14d9bf54cd7938027be5daa2d3';

/// Provider for core words at L1 priority (always visible on main screen)
///
/// Copied from [coreWordsL1].
@ProviderFor(coreWordsL1)
final coreWordsL1Provider = AutoDisposeFutureProvider<List<AacCard>>.internal(
  coreWordsL1,
  name: r'coreWordsL1Provider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$coreWordsL1Hash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CoreWordsL1Ref = AutoDisposeFutureProviderRef<List<AacCard>>;
String _$categoryWordsL1Hash() => r'3474df800192a36a4b2404dbcb9e4e8cc5a5dd23';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// Provider for fringe words in a category at L1 priority
///
/// Copied from [categoryWordsL1].
@ProviderFor(categoryWordsL1)
const categoryWordsL1Provider = CategoryWordsL1Family();

/// Provider for fringe words in a category at L1 priority
///
/// Copied from [categoryWordsL1].
class CategoryWordsL1Family extends Family<AsyncValue<List<AacCard>>> {
  /// Provider for fringe words in a category at L1 priority
  ///
  /// Copied from [categoryWordsL1].
  const CategoryWordsL1Family();

  /// Provider for fringe words in a category at L1 priority
  ///
  /// Copied from [categoryWordsL1].
  CategoryWordsL1Provider call(String categoryId) {
    return CategoryWordsL1Provider(categoryId);
  }

  @override
  CategoryWordsL1Provider getProviderOverride(
    covariant CategoryWordsL1Provider provider,
  ) {
    return call(provider.categoryId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'categoryWordsL1Provider';
}

/// Provider for fringe words in a category at L1 priority
///
/// Copied from [categoryWordsL1].
class CategoryWordsL1Provider extends AutoDisposeFutureProvider<List<AacCard>> {
  /// Provider for fringe words in a category at L1 priority
  ///
  /// Copied from [categoryWordsL1].
  CategoryWordsL1Provider(String categoryId)
    : this._internal(
        (ref) => categoryWordsL1(ref as CategoryWordsL1Ref, categoryId),
        from: categoryWordsL1Provider,
        name: r'categoryWordsL1Provider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$categoryWordsL1Hash,
        dependencies: CategoryWordsL1Family._dependencies,
        allTransitiveDependencies:
            CategoryWordsL1Family._allTransitiveDependencies,
        categoryId: categoryId,
      );

  CategoryWordsL1Provider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.categoryId,
  }) : super.internal();

  final String categoryId;

  @override
  Override overrideWith(
    FutureOr<List<AacCard>> Function(CategoryWordsL1Ref provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: CategoryWordsL1Provider._internal(
        (ref) => create(ref as CategoryWordsL1Ref),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        categoryId: categoryId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<AacCard>> createElement() {
    return _CategoryWordsL1ProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is CategoryWordsL1Provider && other.categoryId == categoryId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, categoryId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin CategoryWordsL1Ref on AutoDisposeFutureProviderRef<List<AacCard>> {
  /// The parameter `categoryId` of this provider.
  String get categoryId;
}

class _CategoryWordsL1ProviderElement
    extends AutoDisposeFutureProviderElement<List<AacCard>>
    with CategoryWordsL1Ref {
  _CategoryWordsL1ProviderElement(super.provider);

  @override
  String get categoryId => (origin as CategoryWordsL1Provider).categoryId;
}

String _$categoryWordsL2Hash() => r'7b7b99c5713c4a22584f3c97df1aa35811828737';

/// Provider for fringe words in a category at L2 priority
///
/// Copied from [categoryWordsL2].
@ProviderFor(categoryWordsL2)
const categoryWordsL2Provider = CategoryWordsL2Family();

/// Provider for fringe words in a category at L2 priority
///
/// Copied from [categoryWordsL2].
class CategoryWordsL2Family extends Family<AsyncValue<List<AacCard>>> {
  /// Provider for fringe words in a category at L2 priority
  ///
  /// Copied from [categoryWordsL2].
  const CategoryWordsL2Family();

  /// Provider for fringe words in a category at L2 priority
  ///
  /// Copied from [categoryWordsL2].
  CategoryWordsL2Provider call(String categoryId) {
    return CategoryWordsL2Provider(categoryId);
  }

  @override
  CategoryWordsL2Provider getProviderOverride(
    covariant CategoryWordsL2Provider provider,
  ) {
    return call(provider.categoryId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'categoryWordsL2Provider';
}

/// Provider for fringe words in a category at L2 priority
///
/// Copied from [categoryWordsL2].
class CategoryWordsL2Provider extends AutoDisposeFutureProvider<List<AacCard>> {
  /// Provider for fringe words in a category at L2 priority
  ///
  /// Copied from [categoryWordsL2].
  CategoryWordsL2Provider(String categoryId)
    : this._internal(
        (ref) => categoryWordsL2(ref as CategoryWordsL2Ref, categoryId),
        from: categoryWordsL2Provider,
        name: r'categoryWordsL2Provider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$categoryWordsL2Hash,
        dependencies: CategoryWordsL2Family._dependencies,
        allTransitiveDependencies:
            CategoryWordsL2Family._allTransitiveDependencies,
        categoryId: categoryId,
      );

  CategoryWordsL2Provider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.categoryId,
  }) : super.internal();

  final String categoryId;

  @override
  Override overrideWith(
    FutureOr<List<AacCard>> Function(CategoryWordsL2Ref provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: CategoryWordsL2Provider._internal(
        (ref) => create(ref as CategoryWordsL2Ref),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        categoryId: categoryId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<AacCard>> createElement() {
    return _CategoryWordsL2ProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is CategoryWordsL2Provider && other.categoryId == categoryId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, categoryId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin CategoryWordsL2Ref on AutoDisposeFutureProviderRef<List<AacCard>> {
  /// The parameter `categoryId` of this provider.
  String get categoryId;
}

class _CategoryWordsL2ProviderElement
    extends AutoDisposeFutureProviderElement<List<AacCard>>
    with CategoryWordsL2Ref {
  _CategoryWordsL2ProviderElement(super.provider);

  @override
  String get categoryId => (origin as CategoryWordsL2Provider).categoryId;
}

String _$wordVariationsHash() => r'21e37b03b3230210471e4c94236714f1399a4859';

/// Provider for grammar variations of a specific word
///
/// Copied from [wordVariations].
@ProviderFor(wordVariations)
const wordVariationsProvider = WordVariationsFamily();

/// Provider for grammar variations of a specific word
///
/// Copied from [wordVariations].
class WordVariationsFamily extends Family<AsyncValue<List<GrammarVariation>>> {
  /// Provider for grammar variations of a specific word
  ///
  /// Copied from [wordVariations].
  const WordVariationsFamily();

  /// Provider for grammar variations of a specific word
  ///
  /// Copied from [wordVariations].
  WordVariationsProvider call(String wordId) {
    return WordVariationsProvider(wordId);
  }

  @override
  WordVariationsProvider getProviderOverride(
    covariant WordVariationsProvider provider,
  ) {
    return call(provider.wordId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'wordVariationsProvider';
}

/// Provider for grammar variations of a specific word
///
/// Copied from [wordVariations].
class WordVariationsProvider
    extends AutoDisposeFutureProvider<List<GrammarVariation>> {
  /// Provider for grammar variations of a specific word
  ///
  /// Copied from [wordVariations].
  WordVariationsProvider(String wordId)
    : this._internal(
        (ref) => wordVariations(ref as WordVariationsRef, wordId),
        from: wordVariationsProvider,
        name: r'wordVariationsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$wordVariationsHash,
        dependencies: WordVariationsFamily._dependencies,
        allTransitiveDependencies:
            WordVariationsFamily._allTransitiveDependencies,
        wordId: wordId,
      );

  WordVariationsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.wordId,
  }) : super.internal();

  final String wordId;

  @override
  Override overrideWith(
    FutureOr<List<GrammarVariation>> Function(WordVariationsRef provider)
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: WordVariationsProvider._internal(
        (ref) => create(ref as WordVariationsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        wordId: wordId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<GrammarVariation>> createElement() {
    return _WordVariationsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is WordVariationsProvider && other.wordId == wordId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, wordId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin WordVariationsRef
    on AutoDisposeFutureProviderRef<List<GrammarVariation>> {
  /// The parameter `wordId` of this provider.
  String get wordId;
}

class _WordVariationsProviderElement
    extends AutoDisposeFutureProviderElement<List<GrammarVariation>>
    with WordVariationsRef {
  _WordVariationsProviderElement(super.provider);

  @override
  String get wordId => (origin as WordVariationsProvider).wordId;
}

String _$wordSearchHash() => r'4f3d84d49ec101c4edf1e3cbd62e87204d9df8b4';

/// Provider for searching words across all categories by label
///
/// Copied from [wordSearch].
@ProviderFor(wordSearch)
const wordSearchProvider = WordSearchFamily();

/// Provider for searching words across all categories by label
///
/// Copied from [wordSearch].
class WordSearchFamily extends Family<AsyncValue<List<AacCard>>> {
  /// Provider for searching words across all categories by label
  ///
  /// Copied from [wordSearch].
  const WordSearchFamily();

  /// Provider for searching words across all categories by label
  ///
  /// Copied from [wordSearch].
  WordSearchProvider call(String query) {
    return WordSearchProvider(query);
  }

  @override
  WordSearchProvider getProviderOverride(
    covariant WordSearchProvider provider,
  ) {
    return call(provider.query);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'wordSearchProvider';
}

/// Provider for searching words across all categories by label
///
/// Copied from [wordSearch].
class WordSearchProvider extends AutoDisposeFutureProvider<List<AacCard>> {
  /// Provider for searching words across all categories by label
  ///
  /// Copied from [wordSearch].
  WordSearchProvider(String query)
    : this._internal(
        (ref) => wordSearch(ref as WordSearchRef, query),
        from: wordSearchProvider,
        name: r'wordSearchProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$wordSearchHash,
        dependencies: WordSearchFamily._dependencies,
        allTransitiveDependencies: WordSearchFamily._allTransitiveDependencies,
        query: query,
      );

  WordSearchProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.query,
  }) : super.internal();

  final String query;

  @override
  Override overrideWith(
    FutureOr<List<AacCard>> Function(WordSearchRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: WordSearchProvider._internal(
        (ref) => create(ref as WordSearchRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        query: query,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<AacCard>> createElement() {
    return _WordSearchProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is WordSearchProvider && other.query == query;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, query.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin WordSearchRef on AutoDisposeFutureProviderRef<List<AacCard>> {
  /// The parameter `query` of this provider.
  String get query;
}

class _WordSearchProviderElement
    extends AutoDisposeFutureProviderElement<List<AacCard>>
    with WordSearchRef {
  _WordSearchProviderElement(super.provider);

  @override
  String get query => (origin as WordSearchProvider).query;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
