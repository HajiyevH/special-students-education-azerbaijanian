import 'dart:io';

/// Service interface for file operations
abstract class FileService {
  /// Get app documents directory path
  Future<String> getAppDirectory();

  /// Save image for a card, returns final URI
  /// Overwrites if exists
  Future<String> saveImage(String cardId, File sourceFile);

  /// Save audio for a card, returns final URI
  /// Overwrites if exists
  Future<String> saveAudio(String cardId, File sourceFile);

  /// Delete media files for a card
  Future<void> deleteCardMedia(String cardId);

  /// Check if file exists (handles both asset:// and file:// URIs)
  Future<bool> fileExists(String uri);

  /// Resolve asset:// or file:// URI to actual path
  /// - asset://symbols/apple.png -> assets/symbols/apple.png
  /// - file://images/abc.jpg -> {appDir}/images/abc.jpg
  String resolvePath(String uri);

  /// Check if URI is a bundled asset
  bool isAssetUri(String uri);

  /// Get the images directory path
  Future<String> getImagesDirectory();

  /// Get the audio directory path
  Future<String> getAudioDirectory();
}
