import '../entities/app_settings.dart';

/// Repository interface for AppSettings operations
abstract class SettingsRepository {
  /// Get current app settings (creates defaults if none exist)
  Future<AppSettings> get();

  /// Update app settings
  Future<void> update(AppSettings settings);

  /// Reset to default settings
  Future<void> reset();

  /// Watch settings for changes
  Stream<AppSettings> watch();
}
