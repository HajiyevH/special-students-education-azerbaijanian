import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import 'file_service.dart';

/// Implementation of FileService for managing local media files
class FileServiceImpl implements FileService {
  String? _appDirectory;
  
  @override
  Future<String> getAppDirectory() async {
    if (_appDirectory != null) return _appDirectory!;
    
    final dir = await getApplicationDocumentsDirectory();
    _appDirectory = dir.path;
    return _appDirectory!;
  }

  @override
  Future<String> getImagesDirectory() async {
    final appDir = await getAppDirectory();
    final imagesDir = Directory(path.join(appDir, 'images'));
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }
    return imagesDir.path;
  }

  @override
  Future<String> getAudioDirectory() async {
    final appDir = await getAppDirectory();
    final audioDir = Directory(path.join(appDir, 'audio'));
    if (!await audioDir.exists()) {
      await audioDir.create(recursive: true);
    }
    return audioDir.path;
  }

  @override
  Future<String> saveImage(String cardId, File sourceFile) async {
    final imagesDir = await getImagesDirectory();
    
    // Determine extension from source file
    final ext = path.extension(sourceFile.path).isNotEmpty 
        ? path.extension(sourceFile.path) 
        : '.jpg';
    
    final targetPath = path.join(imagesDir, '$cardId$ext');
    final targetFile = File(targetPath);
    
    // Copy file to target location (overwrites if exists)
    await sourceFile.copy(targetPath);
    
    // Return file:// URI
    return 'file://images/$cardId$ext';
  }

  @override
  Future<String> saveAudio(String cardId, File sourceFile) async {
    final audioDir = await getAudioDirectory();
    
    // Determine extension from source file
    final ext = path.extension(sourceFile.path).isNotEmpty 
        ? path.extension(sourceFile.path) 
        : '.m4a';
    
    final targetPath = path.join(audioDir, '$cardId$ext');
    
    // Copy file to target location (overwrites if exists)
    await sourceFile.copy(targetPath);
    
    // Return file:// URI
    return 'file://audio/$cardId$ext';
  }

  @override
  Future<void> deleteCardMedia(String cardId) async {
    final imagesDir = await getImagesDirectory();
    final audioDir = await getAudioDirectory();
    
    // Delete image files
    final imageExtensions = ['.jpg', '.jpeg', '.png', '.webp'];
    for (final ext in imageExtensions) {
      final imageFile = File(path.join(imagesDir, '$cardId$ext'));
      if (await imageFile.exists()) {
        await imageFile.delete();
      }
    }
    
    // Delete audio files
    final audioExtensions = ['.m4a', '.wav', '.mp3', '.aac'];
    for (final ext in audioExtensions) {
      final audioFile = File(path.join(audioDir, '$cardId$ext'));
      if (await audioFile.exists()) {
        await audioFile.delete();
      }
    }
  }

  @override
  Future<bool> fileExists(String uri) async {
    if (isAssetUri(uri)) {
      // For bundled assets, we assume they exist if referenced
      // In real usage, you'd check via rootBundle.load
      return true;
    }
    
    final filePath = await resolveToAbsolutePath(uri);
    return File(filePath).existsSync();
  }

  @override
  String resolvePath(String uri) {
    if (isAssetUri(uri)) {
      // asset://symbols/food/apple.png -> assets/symbols/food/apple.png
      final assetPath = uri.replaceFirst('asset://', 'assets/');
      return assetPath;
    } else if (uri.startsWith('file://')) {
      // file://images/abc.jpg -> images/abc.jpg (relative)
      return uri.replaceFirst('file://', '');
    }
    return uri;
  }
  
  /// Resolve URI to absolute filesystem path
  Future<String> resolveToAbsolutePath(String uri) async {
    if (isAssetUri(uri)) {
      // Assets are bundled, return as-is for Flutter to handle
      return uri.replaceFirst('asset://', 'assets/');
    } else if (uri.startsWith('file://')) {
      final appDir = await getAppDirectory();
      final relativePath = uri.replaceFirst('file://', '');
      return path.join(appDir, relativePath);
    }
    return uri;
  }

  @override
  bool isAssetUri(String uri) {
    return uri.startsWith('asset://');
  }
  
  /// Copy a file preserving its contents
  Future<File> copyFile(String sourcePath, String targetPath) async {
    final sourceFile = File(sourcePath);
    final targetFile = File(targetPath);
    
    // Ensure target directory exists
    await targetFile.parent.create(recursive: true);
    
    return sourceFile.copy(targetPath);
  }
  
  /// List all files in a directory
  Future<List<File>> listFiles(String directoryPath) async {
    final dir = Directory(directoryPath);
    if (!await dir.exists()) {
      return [];
    }
    
    final entities = await dir.list().toList();
    return entities.whereType<File>().toList();
  }
  
  /// Get total size of app media files
  Future<int> getTotalMediaSize() async {
    int totalSize = 0;
    
    final imagesDir = Directory(await getImagesDirectory());
    if (await imagesDir.exists()) {
      await for (final file in imagesDir.list(recursive: true)) {
        if (file is File) {
          totalSize += await file.length();
        }
      }
    }
    
    final audioDir = Directory(await getAudioDirectory());
    if (await audioDir.exists()) {
      await for (final file in audioDir.list(recursive: true)) {
        if (file is File) {
          totalSize += await file.length();
        }
      }
    }
    
    return totalSize;
  }
}
