import 'dart:async';
import 'dart:io';
import 'package:aac_app/services/audio_service_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:record/record.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import '../test_utils/fake_path_provider.dart';

class MockPlayer extends Mock implements AudioPlayer {}

class MockRecorder extends Mock implements AudioRecorder {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MockPlayer player;
  late MockRecorder recorder;
  late AudioServiceImpl service;
  late Directory root;
  late PathProviderPlatform previous;
  setUpAll(() => registerFallbackValue(const RecordConfig()));
  setUp(() async {
    root = await Directory.systemTemp.createTemp('sesim_audio_');
    previous = PathProviderPlatform.instance;
    PathProviderPlatform.instance = FakePathProviderPlatform()
      ..setDocumentsPath(root.path);
    player = MockPlayer();
    recorder = MockRecorder();
    when(() => player.stop()).thenAnswer((_) async {});
    when(() => player.play()).thenAnswer((_) async {});
    when(
      () => player.setAsset(any()),
    ).thenAnswer((_) async => const Duration(seconds: 1));
    when(
      () => player.setFilePath(any()),
    ).thenAnswer((_) async => const Duration(seconds: 1));
    service = AudioServiceImpl(player: player, recorder: recorder);
  });
  tearDown(() async {
    PathProviderPlatform.instance = previous;
    await root.delete(recursive: true);
  });

  test('finished clips are not reported as audible playback', () {
    when(() => player.playing).thenReturn(true);
    when(() => player.processingState).thenReturn(ProcessingState.ready);
    expect(service.isPlaying, isTrue);
    when(() => player.processingState).thenReturn(ProcessingState.completed);
    expect(service.isPlaying, isFalse);
    when(() => player.playing).thenReturn(false);
    expect(service.isPlaying, isFalse);
  });

  test(
    'relative, absolute and standard file URIs load local recordings',
    () async {
      final file = File('${root.path}/audio/voice.m4a');
      await file.parent.create();
      await file.writeAsBytes([1]);
      for (final uri in [
        'file://audio/voice.m4a',
        file.path,
        file.uri.toString(),
      ]) {
        await service.play(uri);
      }
      verify(() => player.setFilePath(file.path)).called(3);
      verifyNever(() => player.setUrl(any()));
    },
  );

  test(
    'a failed or missing clip does not hang the rest of the sentence',
    () async {
      when(
        () => player.setAsset('assets/audio/broken.wav'),
      ).thenThrow(Exception('Broken audio'));
      await service
          .playSequence([
            null,
            '',
            'file://audio/missing.m4a',
            'asset://audio/broken.wav',
            'asset://audio/good.wav',
          ])
          .timeout(const Duration(seconds: 2));
      verify(() => player.setAsset('assets/audio/good.wav')).called(1);
      verify(() => player.play()).called(1);
    },
  );

  test('a new tap cancels the remaining sentence clips', () async {
    final started = Completer<void>();
    final playback = Completer<void>();
    var plays = 0;
    when(() => player.play()).thenAnswer((_) {
      plays++;
      if (plays == 1) {
        started.complete();
        return playback.future;
      }
      return Future<void>.value();
    });
    when(() => player.stop()).thenAnswer((_) async {
      if (started.isCompleted && !playback.isCompleted) playback.complete();
    });
    final sentence = service.playSequence([
      'asset://audio/first.wav',
      'asset://audio/second.wav',
    ]);
    await started.future;
    await service.play('asset://audio/new.wav');
    await sentence;
    verifyNever(() => player.setAsset('assets/audio/second.wav'));
    verify(() => player.setAsset('assets/audio/new.wav')).called(1);
  });

  test('failed recorder start leaves recording state false', () async {
    when(() => recorder.hasPermission()).thenAnswer((_) async => true);
    when(
      () => recorder.start(any(), path: any(named: 'path')),
    ).thenThrow(Exception('Microphone busy'));
    await expectLater(
      service.startRecording('${root.path}/voice.m4a'),
      throwsException,
    );
    expect(service.isRecording, false);
  });
}
