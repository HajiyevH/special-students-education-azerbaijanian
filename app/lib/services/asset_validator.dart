import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Service to validate if asset URIs reference files that actually exist
class AssetValidator {
  final AssetBundle _assetBundle;

  AssetValidator({AssetBundle? assetBundle})
      : _assetBundle = assetBundle ?? rootBundle;

  /// Validate a list of asset URIs
  /// Returns a list of invalid URIs (URIs where the file was not found)
  /// 
  /// - Skips non-asset URIs (anything not starting with "asset://")
  /// - Attempts to load each asset:// URI
  /// - Returns URIs that fail to load
  Future<List<String>> validateAssets(List<String> assetUris) async {
    final invalidUris = <String>[];
    
    for (final uri in assetUris) {
      if (uri.isEmpty) {
        // Skip empty URIs
        continue;
      }
      
      if (!uri.startsWith('asset://')) {
        // Skip non-asset URIs (e.g., file://, http://)
        continue;
      }
      
      // Convert asset:// URI to asset path
      final assetPath = uri.replaceFirst('asset://', 'assets/');
      
      try {
        // Try to load the asset - this will throw if file doesn't exist
        await _assetBundle.load(assetPath);
      } catch (e) {
        invalidUris.add(uri);
        debugPrint('Invalid asset URI: $uri (path: $assetPath) - Error: $e');
      }
    }
    
    return invalidUris;
  }

  /// Validate assets from card data
  /// Extracts all imageUri and audioUri fields and validates them
  /// Returns a map of cardId -> list of invalid URIs for that card
  Future<Map<String, List<String>>> validateCardAssets(
    List<Map<String, dynamic>> cardsList,
  ) async {
    final invalidCardAssets = <String, List<String>>{};
    
    for (final card in cardsList) {
      final cardId = card['id'] as String;
      final invalidUris = <String>[];
      
      // Check image_uri
      final imageUri = card['image_uri'] as String?;
      if (imageUri != null && imageUri.isNotEmpty && imageUri.startsWith('asset://')) {
        final assetPath = imageUri.replaceFirst('asset://', 'assets/');
        try {
          await _assetBundle.load(assetPath);
        } catch (e) {
          invalidUris.add(imageUri);
          debugPrint('Invalid image asset for card $cardId: $imageUri - Error: $e');
        }
      }
      
      // Check audio_uri
      final audioUri = card['audio_uri'] as String?;
      if (audioUri != null && audioUri.isNotEmpty && audioUri.startsWith('asset://')) {
        final assetPath = audioUri.replaceFirst('asset://', 'assets/');
        try {
          await _assetBundle.load(assetPath);
        } catch (e) {
          invalidUris.add(audioUri);
          debugPrint('Invalid audio asset for card $cardId: $audioUri - Error: $e');
        }
      }
      
      if (invalidUris.isNotEmpty) {
        invalidCardAssets[cardId] = invalidUris;
      }
    }
    
    return invalidCardAssets;
  }
}
