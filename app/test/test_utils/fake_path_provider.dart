import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

/// Fake implementation of PathProviderPlatform for testing
class FakePathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  
  String? _tempPath;
  String? _appSupportPath;
  String? _docsPath;

  void setTempPath(String path) => _tempPath = path;
  void setAppSupportPath(String path) => _appSupportPath = path;
  void setDocumentsPath(String path) => _docsPath = path;

  @override
  Future<String?> getTemporaryPath() async {
    return _tempPath ?? '/tmp/fake_temp';
  }

  @override
  Future<String?> getApplicationSupportPath() async {
    return _appSupportPath ?? '/tmp/fake_app_support';
  }

  @override
  Future<String?> getApplicationDocumentsPath() async {
    return _docsPath ?? '/tmp/fake_documents';
  }

  @override
  Future<String?> getDownloadsPath() async {
    return '/tmp/fake_downloads';
  }

  @override
  Future<String?> getLibraryPath() async {
    return '/tmp/fake_library';
  }

  @override
  Future<String?> getApplicationCachePath() async {
    return '/tmp/fake_cache';
  }

  @override
  Future<String?> getExternalStoragePath() async {
    return null;
  }

  @override
  Future<List<String>?> getExternalCachePaths() async {
    return null;
  }

  @override
  Future<List<String>?> getExternalStoragePaths({
    StorageDirectory? type,
  }) async {
    return null;
  }
}
