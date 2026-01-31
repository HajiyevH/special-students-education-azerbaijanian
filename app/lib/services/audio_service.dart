/// Service interface for audio playback and recording
abstract class AudioService {
  /// Play a single audio file
  /// Returns immediately, audio plays async
  /// If uri is null/empty, does nothing (no crash)
  Future<void> play(String? uri);

  /// Play multiple audio files sequentially
  /// Skips any null/empty URIs in the list
  Future<void> playSequence(List<String?> uris);

  /// Stop any currently playing audio
  Future<void> stop();

  /// Start recording to the given path
  Future<void> startRecording(String path);

  /// Stop recording and return the final path
  Future<String?> stopRecording();

  /// Check if currently recording
  bool get isRecording;

  /// Check if currently playing
  bool get isPlaying;

  /// Dispose resources
  Future<void> dispose();
}
