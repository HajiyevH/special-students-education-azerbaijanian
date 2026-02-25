import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import 'audio_service.dart';

/// Concrete implementation of AudioService using just_audio and record
class AudioServiceImpl implements AudioService {
  final AudioPlayer _player = AudioPlayer();
  final AudioRecorder _recorder = AudioRecorder();
  
  bool _isRecording = false;
  String? _appDirectory;

  /// Get the app documents directory (cached)
  Future<String> _getAppDirectory() async {
    if (_appDirectory != null) return _appDirectory!;
    final dir = await getApplicationDocumentsDirectory();
    _appDirectory = dir.path;
    return _appDirectory!;
  }

  @override
  bool get isRecording => _isRecording;

  @override
  bool get isPlaying => _player.playing;

  @override
  Future<void> play(String? uri) async {
    if (uri == null || uri.isEmpty) return;

    try {
      await _player.stop();
      
      if (uri.startsWith('asset://')) {
        // Convert asset:// URI to Flutter asset path
        final assetPath = uri.replaceFirst('asset://', 'assets/');
        await _player.setAsset(assetPath);
      } else if (uri.startsWith('file://')) {
        // File URI - resolve to absolute path for recorded audio
        final relativePath = uri.replaceFirst('file://', '');
        final appDir = await _getAppDirectory();
        final absolutePath = '$appDir/$relativePath';
        await _player.setFilePath(absolutePath);
      } else {
        // Assume it's a direct path or URL
        await _player.setUrl(uri);
      }
      
      await _player.play();
    } on PlatformException catch (e) {
      // Asset not found - log for debugging
      debugPrint('Audio asset not found: $uri - Error: $e');
    } catch (e) {
      // Other errors - log for debugging
      debugPrint('Audio playback error for $uri: $e');
    }
  }

  @override
  Future<void> playSequence(List<String?> uris) async {
    for (final uri in uris) {
      if (uri == null || uri.isEmpty) continue;
      
      await play(uri);
      
      // Wait for playback to complete
      await _player.playerStateStream.firstWhere(
        (state) => state.processingState == ProcessingState.completed,
      );
      
      // Small gap between clips for natural speech flow
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }

  @override
  Future<void> stop() async {
    await _player.stop();
  }

  @override
  Future<void> startRecording(String path) async {
    if (_isRecording) {
      await stopRecording();
    }

    // Check permission
    if (!await _recorder.hasPermission()) {
      throw Exception('Microphone permission not granted');
    }

    _isRecording = true;

    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 128000,
        sampleRate: 44100,
      ),
      path: path,
    );
  }

  @override
  Future<String?> stopRecording() async {
    if (!_isRecording) return null;

    final path = await _recorder.stop();
    _isRecording = false;
    
    return path;
  }

  @override
  Future<void> dispose() async {
    if (_isRecording) {
      await _recorder.stop();
    }
    await _recorder.dispose();
    await _player.dispose();
  }
}
