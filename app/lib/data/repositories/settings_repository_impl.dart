import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../database/daos/settings_dao.dart';

/// Concrete implementation of SettingsRepository using Drift DAO
class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsDao _dao;

  SettingsRepositoryImpl(this._dao);

  @override
  Future<AppSettings> get() => _dao.get();

  @override
  Future<void> update(AppSettings settings) => _dao.updateSettings(settings);

  @override
  Future<void> reset() => _dao.reset();

  @override
  Stream<AppSettings> watch() => _dao.watch();
}
