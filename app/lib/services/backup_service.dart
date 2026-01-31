/// Service interface for backup and restore operations
abstract class BackupService {
  /// Export full app state to zip file
  /// Returns path to created zip
  Future<String> exportBackup();

  /// Import backup from zip file
  /// Validates structure first
  /// Applies atomically (all or nothing)
  Future<void> importBackup(String zipPath);

  /// Validate zip structure without importing
  /// Returns null if valid, error message if invalid
  Future<String?> validateBackup(String zipPath);
}
