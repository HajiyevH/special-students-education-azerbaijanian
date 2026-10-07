import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:record/record.dart';

import 'audio_service.dart';

/// Concrete implementation of AudioService using just_audio and record
class AudioServiceImpl implements AudioService {
  final AudioPlayer _player;
  final AudioRecorder _recorder;
  int _operation = 0;
  Future<void> _loadQueue = Future<void>.value();

  AudioServiceImpl({AudioPlayer? player, AudioRecorder? recorder})
    : _player = player ?? AudioPlayer(),
      _recorder = recorder ?? AudioRecorder();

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
  bool get isPlaying =>
      _player.playing && _player.processingState != ProcessingState.completed;

  @override
  Future<void> play(String? uri) async {
    final operation = ++_operation;
    await _playClip(uri, operation);
  }

  Future<void> _playClip(String? uri, int operation) async {
    if (uri == null || uri.trim().isEmpty) return;
    try {
      Future<void>? playback;
      // Serialize source changes. New taps cancel older requests and sequences.
      _loadQueue = _loadQueue.catchError((Object _) {}).then((_) async {
        if (operation != _operation) return;
        await _player.stop();
        if (operation != _operation) return;
        if (uri.startsWith('asset://')) {
          // Convert asset:// URI to Flutter asset path
          final assetPath = uri.replaceFirst('asset://', 'assets/');
          await _player.setAsset(assetPath);
        } else {
          // File URI - resolve to absolute path for recorded audio
          final filePath = uri.startsWith('file:///')
              ? Uri.parse(uri).toFilePath()
              : uri.startsWith('file://')
              ? path.join(await _getAppDirectory(), uri.substring(7))
              : uri;
          if (!await File(filePath).exists()) {
            throw FileSystemException('Audio file not found', filePath);
          }
          await _player.setFilePath(filePath);
        }
        if (operation != _operation) return;
        // just_audio completes this future when playback ends or is stopped.
        playback = _player.play();
      });
      await _loadQueue;
      if (playback != null) await playback;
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
    final operation = ++_operation;
    final clips = uris
        .whereType<String>()
        .where((uri) => uri.trim().isNotEmpty)
        .toList();
    for (var index = 0; index < clips.length; index++) {
      final uri = clips[index];
      if (operation != _operation) return;
      await _playClip(uri, operation);
      if (operation != _operation) return;

      // Give each word a short, readable boundary without slowing the voice.
      if (index < clips.length - 1) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    }
  }

  @override
  Future<void> stop() async {
    ++_operation;
    await _loadQueue.catchError((Object _) {});
    await _player.stop();
  }

  @override
  Future<void> startRecording(String path) async {
    await stop();
    if (_isRecording) {
      await stopRecording();
    }

    // Check permission
    if (!await _recorder.hasPermission()) {
      throw Exception('Microphone permission not granted');
    }

    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 128000,
        sampleRate: 44100,
      ),
      path: path,
    );
    _isRecording = true;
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
    await stop();
    if (_isRecording) {
      await _recorder.stop();
    }
    await _recorder.dispose();
    await _player.dispose();
  }
}
