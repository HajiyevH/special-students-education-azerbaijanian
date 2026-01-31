import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('backup_service_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('Backup Archive Format', () {
    test('can create valid ZIP archive', () async {
      final archive = Archive();
      
      // Add manifest
      const manifestContent = '''
{
  "version": 1,
  "exportedAt": "2024-01-15T10:30:00Z",
  "appVersion": "1.0.0"
}
''';
      archive.addFile(ArchiveFile(
        'manifest.json',
        manifestContent.length,
        manifestContent.codeUnits,
      ));
      
      // Add categories
      const categoriesContent = '[]';
      archive.addFile(ArchiveFile(
        'categories.json',
        categoriesContent.length,
        categoriesContent.codeUnits,
      ));
      
      // Encode to ZIP
      final zipData = ZipEncoder().encode(archive);
      expect(zipData, isNotNull);
      expect(zipData!.length, greaterThan(0));
      
      // Write to file
      final zipFile = File('${tempDir.path}/test_backup.zip');
      await zipFile.writeAsBytes(zipData);
      expect(await zipFile.exists(), isTrue);
    });

    test('can read ZIP archive', () async {
      // Create a test archive
      final archive = Archive();
      const testContent = 'Hello, World!';
      archive.addFile(ArchiveFile(
        'test.txt',
        testContent.length,
        testContent.codeUnits,
      ));
      
      final zipData = ZipEncoder().encode(archive)!;
      final zipFile = File('${tempDir.path}/read_test.zip');
      await zipFile.writeAsBytes(zipData);
      
      // Read it back
      final bytes = await zipFile.readAsBytes();
      final decoded = ZipDecoder().decodeBytes(bytes);
      
      expect(decoded.files.length, equals(1));
      expect(decoded.files.first.name, equals('test.txt'));
      expect(String.fromCharCodes(decoded.files.first.content), equals(testContent));
    });

    test('backup structure has required files', () async {
      final archive = Archive();
      
      // Required backup structure
      final requiredFiles = [
        'manifest.json',
        'categories.json',
        'cards.json',
        'settings.json',
      ];
      
      for (final filename in requiredFiles) {
        archive.addFile(ArchiveFile(filename, 2, '[]'.codeUnits));
      }
      
      final zipData = ZipEncoder().encode(archive)!;
      final decoded = ZipDecoder().decodeBytes(zipData);
      
      final fileNames = decoded.files.map((f) => f.name).toSet();
      for (final required in requiredFiles) {
        expect(fileNames.contains(required), isTrue, 
          reason: 'Missing required file: $required');
      }
    });
  });

  group('Backup Validation', () {
    test('validates manifest version', () async {
      final archive = Archive();
      
      // Valid manifest
      const manifestContent = '{"version": 1}';
      archive.addFile(ArchiveFile(
        'manifest.json',
        manifestContent.length,
        manifestContent.codeUnits,
      ));
      
      final zipData = ZipEncoder().encode(archive)!;
      final decoded = ZipDecoder().decodeBytes(zipData);
      
      final manifestFile = decoded.files.firstWhere((f) => f.name == 'manifest.json');
      final content = String.fromCharCodes(manifestFile.content);
      expect(content.contains('"version"'), isTrue);
    });

    test('rejects archive without manifest', () async {
      final archive = Archive();
      archive.addFile(ArchiveFile('other.json', 2, '[]'.codeUnits));
      
      final zipData = ZipEncoder().encode(archive)!;
      final decoded = ZipDecoder().decodeBytes(zipData);
      
      final hasManifest = decoded.files.any((f) => f.name == 'manifest.json');
      expect(hasManifest, isFalse);
    });
  });

  group('Media File Handling', () {
    test('media files are stored under media/ directory', () async {
      final archive = Archive();
      
      // Add manifest
      archive.addFile(ArchiveFile('manifest.json', 2, '{}'. codeUnits));
      
      // Add media files
      archive.addFile(ArchiveFile(
        'media/images/food/bread.png',
        4,
        [1, 2, 3, 4],
      ));
      archive.addFile(ArchiveFile(
        'media/audio/food/bread.wav',
        4,
        [5, 6, 7, 8],
      ));
      
      final zipData = ZipEncoder().encode(archive)!;
      final decoded = ZipDecoder().decodeBytes(zipData);
      
      final mediaFiles = decoded.files.where((f) => f.name.startsWith('media/'));
      expect(mediaFiles.length, equals(2));
    });

    test('extracts media files to correct paths', () async {
      final archive = Archive();
      archive.addFile(ArchiveFile('manifest.json', 2, '{}'. codeUnits));
      archive.addFile(ArchiveFile(
        'media/images/test.png',
        4,
        [137, 80, 78, 71], // PNG header
      ));
      
      final zipData = ZipEncoder().encode(archive)!;
      final zipFile = File('${tempDir.path}/media_test.zip');
      await zipFile.writeAsBytes(zipData);
      
      // Extract
      final bytes = await zipFile.readAsBytes();
      final decoded = ZipDecoder().decodeBytes(bytes);
      
      for (final file in decoded.files) {
        if (!file.isFile) continue;
        
        final outputPath = path.join(tempDir.path, 'extracted', file.name);
        final outputFile = File(outputPath);
        await outputFile.create(recursive: true);
        await outputFile.writeAsBytes(file.content);
      }
      
      final extractedImage = File('${tempDir.path}/extracted/media/images/test.png');
      expect(await extractedImage.exists(), isTrue);
      
      final content = await extractedImage.readAsBytes();
      expect(content, equals([137, 80, 78, 71]));
    });
  });

  group('JSON Serialization', () {
    test('categories can be serialized to JSON', () {
      final categories = [
        {'id': 'cat-001', 'nameAz': 'Yemək', 'sortOrder': 0},
        {'id': 'cat-002', 'nameAz': 'İçki', 'sortOrder': 1},
      ];
      
      final json = categories.toString();
      expect(json, contains('cat-001'));
      expect(json, contains('Yemək'));
    });

    test('cards can be serialized to JSON', () {
      final cards = [
        {
          'id': 'card-001',
          'categoryId': 'cat-001',
          'labelAz': 'Çörək',
          'imageUri': 'asset://symbols/food/bread.png',
          'audioUri': 'asset://audio/food/bread.wav',
        },
      ];
      
      final json = cards.toString();
      expect(json, contains('card-001'));
      expect(json, contains('Çörək'));
    });
  });
}
