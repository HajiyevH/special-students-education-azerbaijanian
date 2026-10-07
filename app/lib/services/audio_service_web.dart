import 'dart:js_interop';
import 'audio_service.dart';

@JS('sesimAudio.playSequence')
external JSPromise<JSAny?> _playSequence(JSArray<JSString> uris);
@JS('sesimAudio.stop')
external void _stop();
@JS('sesimAudio.isPlaying')
external JSBoolean get _isPlaying;

AudioService createAudioService() => BrowserAudioService();

/// Bundled-asset playback in the UI preview; native recording stays native.
class BrowserAudioService implements AudioService {
  @override
  bool get isPlaying => _isPlaying.toDart;
  @override
  bool get isRecording => false;
  @override
  Future<void> play(String? uri) => playSequence([uri]);
  @override
  Future<void> playSequence(List<String?> uris) async {
    final clips = uris.whereType<String>().where((u) => u.trim().isNotEmpty);
    if (clips.isEmpty) return;
    await _playSequence(clips.map((u) => u.toJS).toList().toJS).toDart;
  }

  @override
  Future<void> stop() async => _stop();
  @override
  Future<void> startRecording(String path) async =>
      throw UnsupportedError('Recording requires the installed app.');
  @override
  Future<String?> stopRecording() async => null;
  @override
  Future<void> dispose() => stop();
}
