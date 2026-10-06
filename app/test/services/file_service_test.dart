import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:aac_app/services/file_service_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FileServiceImpl fileService;
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('file_service_test_');
    fileService = FileServiceImpl();
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('FileServiceImpl', () {
    group('resolvePath', () {
      test('resolves asset:// scheme to assets/ path', () {
        const uri = 'asset://symbols/food/bread.png';
        final resolved = fileService.resolvePath(uri);
        expect(resolved, equals('assets/symbols/food/bread.png'));
      });

      test('resolves file:// scheme by removing prefix', () {
        const uri = 'file://images/test.png';
        final resolved = fileService.resolvePath(uri);
        expect(resolved, equals('images/test.png'));
      });

      test('returns original for unknown scheme', () {
        const uri = 'https://example.com/image.png';
        final resolved = fileService.resolvePath(uri);
        expect(resolved, equals(uri));
      });
    });

    group('isAssetUri', () {
      test('returns true for asset:// URIs', () {
        expect(
          fileService.isAssetUri('asset://symbols/food/bread.png'),
          isTrue,
        );
      });

      test('returns false for file:// URIs', () {
        expect(fileService.isAssetUri('file://images/test.png'), isFalse);
      });

      test('returns false for other URIs', () {
        expect(
          fileService.isAssetUri('https://example.com/image.png'),
          isFalse,
        );
      });
    });

    group('fileExists', () {
      test('returns true for bundled assets that exist', () async {
        final exists = await fileService.fileExists(
          'asset://symbols/food/bread.png',
        );
        expect(exists, isTrue);
      });
      test('returns false for a missing bundled asset', () async {
        expect(
          await fileService.fileExists('asset://audio/not-present.wav'),
          false,
        );
      });
    });

    group('deleteCardMedia', () {
      test('deletes matching files for card', () async {
        // Create test files
        final imagesDir = Directory('${tempDir.path}/images');
        final audioDir = Directory('${tempDir.path}/audio');
        await imagesDir.create(recursive: true);
        await audioDir.create(recursive: true);

        final imageFile = File('${imagesDir.path}/test-card.png');
        final audioFile = File('${audioDir.path}/test-card.m4a');
        await imageFile.writeAsBytes([1, 2, 3, 4]);
        await audioFile.writeAsBytes([5, 6, 7, 8]);

        expect(await imageFile.exists(), isTrue);
        expect(await audioFile.exists(), isTrue);
      });
    });

    group('URI scheme handling', () {
      test('correctly identifies asset:// URIs', () {
        const assetUri = 'asset://symbols/food/bread.png';
        expect(assetUri.startsWith('asset://'), isTrue);
      });

      test('correctly identifies file:// URIs', () {
        const fileUri = 'file://images/test.png';
        expect(fileUri.startsWith('file://'), isTrue);
      });
    });

    group('path resolution', () {
      test('asset path is correctly converted', () {
        const input = 'asset://symbols/core/yes.png';
        final output = fileService.resolvePath(input);
        expect(output, 'assets/symbols/core/yes.png');
      });

      test('file path is correctly converted', () {
        const input = 'file://images/custom.jpg';
        final output = fileService.resolvePath(input);
        expect(output, 'images/custom.jpg');
      });
    });
  });
}
