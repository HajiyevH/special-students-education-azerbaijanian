import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter/services.dart';

import 'package:aac_app/services/asset_validator.dart';

class MockAssetBundle extends Mock implements AssetBundle {}

void main() {
  group('AssetValidator', () {
    late MockAssetBundle mockAssetBundle;
    late AssetValidator validator;

    setUp(() {
      mockAssetBundle = MockAssetBundle();
      validator = AssetValidator(assetBundle: mockAssetBundle);
    });

    group('validateAssets', () {
      test('returns empty list for valid asset URIs', () async {
        // Arrange
        when(() => mockAssetBundle.load('assets/symbols/food/apple.png'))
            .thenAnswer((_) async => ByteData(0));
        when(() => mockAssetBundle.load('assets/symbols/food/bread.png'))
            .thenAnswer((_) async => ByteData(0));

        final uris = [
          'asset://symbols/food/apple.png',
          'asset://symbols/food/bread.png',
        ];

        // Act
        final invalid = await validator.validateAssets(uris);

        // Assert
        expect(invalid, isEmpty);
      });

      test('detects invalid asset URIs', () async {
        // Arrange
        when(() => mockAssetBundle.load('assets/symbols/food/missing.png'))
            .thenThrow(Exception('Asset not found'));

        final uris = [
          'asset://symbols/food/missing.png',
        ];

        // Act
        final invalid = await validator.validateAssets(uris);

        // Assert
        expect(invalid, equals(['asset://symbols/food/missing.png']));
      });

      test('skips empty URIs', () async {
        // Arrange
        final uris = ['', 'asset://symbols/food/apple.png'];
        when(() => mockAssetBundle.load('assets/symbols/food/apple.png'))
            .thenAnswer((_) async => ByteData(0));

        // Act
        final invalid = await validator.validateAssets(uris);

        // Assert
        expect(invalid, isEmpty);
      });

      test('skips non-asset URIs', () async {
        // Arrange
        final uris = [
          'file:///path/to/file.png',
          'http://example.com/image.png',
          '',
        ];

        // Act
        final invalid = await validator.validateAssets(uris);

        // Assert
        expect(invalid, isEmpty);
        verifyNever(() => mockAssetBundle.load(any()));
      });

      test('handles mixed valid and invalid URIs', () async {
        // Arrange
        when(() => mockAssetBundle.load('assets/symbols/food/apple.png'))
            .thenAnswer((_) async => ByteData(0));
        when(() => mockAssetBundle.load('assets/symbols/food/missing.png'))
            .thenThrow(Exception('Asset not found'));

        final uris = [
          'asset://symbols/food/apple.png',
          'asset://symbols/food/missing.png',
          'file:///local/file.png',
          '',
        ];

        // Act
        final invalid = await validator.validateAssets(uris);

        // Assert
        expect(invalid, equals(['asset://symbols/food/missing.png']));
      });
    });

    group('validateCardAssets', () {
      test('returns empty map for cards with all valid assets', () async {
        // Arrange
        when(() => mockAssetBundle.load('assets/symbols/food/apple.png'))
            .thenAnswer((_) async => ByteData(0));
        when(() => mockAssetBundle.load('assets/audio/food/apple.wav'))
            .thenAnswer((_) async => ByteData(0));

        final cards = [
          {
            'id': 'card-001',
            'image_uri': 'asset://symbols/food/apple.png',
            'audio_uri': 'asset://audio/food/apple.wav',
          },
        ];

        // Act
        final invalid = await validator.validateCardAssets(cards);

        // Assert
        expect(invalid, isEmpty);
      });

      test('detects cards with missing image assets', () async {
        // Arrange
        when(() => mockAssetBundle.load('assets/symbols/food/missing.png'))
            .thenThrow(Exception('Asset not found'));

        final cards = [
          {
            'id': 'card-001',
            'image_uri': 'asset://symbols/food/missing.png',
            'audio_uri': '',
          },
        ];

        // Act
        final invalid = await validator.validateCardAssets(cards);

        // Assert
        expect(invalid.keys, contains('card-001'));
        expect(invalid['card-001'], contains('asset://symbols/food/missing.png'));
      });

      test('detects cards with missing audio assets', () async {
        // Arrange
        when(() => mockAssetBundle.load('assets/symbols/food/apple.png'))
            .thenAnswer((_) async => ByteData(0));
        when(() => mockAssetBundle.load('assets/audio/food/missing.wav'))
            .thenThrow(Exception('Asset not found'));

        final cards = [
          {
            'id': 'card-001',
            'image_uri': 'asset://symbols/food/apple.png',
            'audio_uri': 'asset://audio/food/missing.wav',
          },
        ];

        // Act
        final invalid = await validator.validateCardAssets(cards);

        // Assert
        expect(invalid.keys, contains('card-001'));
        expect(invalid['card-001'], contains('asset://audio/food/missing.wav'));
      });

      test('handles cards with both missing image and audio', () async {
        // Arrange
        when(() => mockAssetBundle.load('assets/symbols/food/missing.png'))
            .thenThrow(Exception('Asset not found'));
        when(() => mockAssetBundle.load('assets/audio/food/missing.wav'))
            .thenThrow(Exception('Asset not found'));

        final cards = [
          {
            'id': 'card-001',
            'image_uri': 'asset://symbols/food/missing.png',
            'audio_uri': 'asset://audio/food/missing.wav',
          },
        ];

        // Act
        final invalid = await validator.validateCardAssets(cards);

        // Assert
        expect(invalid.keys, contains('card-001'));
        expect(invalid['card-001'], containsAll([
          'asset://symbols/food/missing.png',
          'asset://audio/food/missing.wav',
        ]));
      });

      test('skips empty image/audio URIs', () async {
        // Arrange
        final cards = [
          {
            'id': 'card-001',
            'image_uri': '',
            'audio_uri': '',
          },
        ];

        // Act
        final invalid = await validator.validateCardAssets(cards);

        // Assert
        expect(invalid, isEmpty);
        verifyNever(() => mockAssetBundle.load(any()));
      });

      test('skips non-asset URIs in cards', () async {
        // Arrange
        final cards = [
          {
            'id': 'card-001',
            'image_uri': 'file:///local/image.png',
            'audio_uri': 'http://example.com/audio.wav',
          },
        ];

        // Act
        final invalid = await validator.validateCardAssets(cards);

        // Assert
        expect(invalid, isEmpty);
        verifyNever(() => mockAssetBundle.load(any()));
      });

      test('handles null image and audio URIs', () async {
        // Arrange
        final cards = [
          {
            'id': 'card-001',
            'image_uri': null,
            'audio_uri': null,
          },
        ];

        // Act
        final invalid = await validator.validateCardAssets(cards);

        // Assert
        expect(invalid, isEmpty);
        verifyNever(() => mockAssetBundle.load(any()));
      });

      test('handles multiple cards with mixed results', () async {
        // Arrange
        when(() => mockAssetBundle.load('assets/symbols/food/apple.png'))
            .thenAnswer((_) async => ByteData(0));
        when(() => mockAssetBundle.load('assets/symbols/food/missing.png'))
            .thenThrow(Exception('Asset not found'));
        when(() => mockAssetBundle.load('assets/symbols/food/banana.png'))
            .thenAnswer((_) async => ByteData(0));

        final cards = [
          {
            'id': 'card-001',
            'image_uri': 'asset://symbols/food/apple.png',
            'audio_uri': '',
          },
          {
            'id': 'card-002',
            'image_uri': 'asset://symbols/food/missing.png',
            'audio_uri': '',
          },
          {
            'id': 'card-003',
            'image_uri': 'asset://symbols/food/banana.png',
            'audio_uri': '',
          },
        ];

        // Act
        final invalid = await validator.validateCardAssets(cards);

        // Assert
        expect(invalid.length, 1);
        expect(invalid.keys, contains('card-002'));
        expect(invalid['card-002'], contains('asset://symbols/food/missing.png'));
      });
    });
  });
}

