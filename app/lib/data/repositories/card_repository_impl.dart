import '../../domain/entities/card.dart' as domain;
import '../../domain/entities/grammar_variation.dart';
import '../../domain/repositories/card_repository.dart';
import '../database/daos/card_dao.dart';

/// Concrete implementation of CardRepository using Drift DAO
class CardRepositoryImpl implements CardRepository {
  final CardDao _dao;

  CardRepositoryImpl(this._dao);

  @override
  Future<List<domain.AacCard>> getAll() => _dao.getAll();
  @override
  Stream<List<domain.AacCard>> watchAll() => _dao.watchAll();
  @override
  Future<List<GrammarVariation>> getVariations(String wordId) =>
      _dao.attachedDatabase.grammarVariationDao.getVariationsForWord(wordId);

  @override
  Future<List<domain.AacCard>> getByCategory(
    String categoryId, {
    bool visibleOnly = true,
  }) => _dao.getByCategory(categoryId, visibleOnly: visibleOnly);

  @override
  Future<List<domain.AacCard>> getCoreWords({bool visibleOnly = true}) =>
      _dao.getCoreWords(visibleOnly: visibleOnly);

  @override
  Future<domain.AacCard?> getById(String id) => _dao.getById(id);

  @override
  Future<void> insert(domain.AacCard card) => _dao.insertCard(card);

  @override
  Future<void> update(domain.AacCard card) => _dao.updateCard(card);

  @override
  Future<void> delete(String id) => _dao.deleteCard(id);

  @override
  Future<void> updateSortOrder(String categoryId, List<String> orderedIds) =>
      _dao.updateSortOrder(categoryId, orderedIds);

  @override
  Future<bool> hasAny() => _dao.hasAny();

  @override
  Stream<List<domain.AacCard>> watchByCategory(
    String categoryId, {
    bool visibleOnly = true,
  }) => _dao.watchByCategory(categoryId, visibleOnly: visibleOnly);

  @override
  Stream<List<domain.AacCard>> watchCoreWords({bool visibleOnly = true}) =>
      _dao.watchCoreWords(visibleOnly: visibleOnly);

  @override
  Future<void> insertAll(List<domain.AacCard> cards) => _dao.insertAll(cards);
}
