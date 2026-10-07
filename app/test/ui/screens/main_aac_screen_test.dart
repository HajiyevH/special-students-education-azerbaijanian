import 'dart:io';
import 'dart:ui' as ui;
import 'package:aac_app/domain/entities/app_settings.dart';
import 'package:aac_app/domain/entities/card.dart';
import 'package:aac_app/domain/entities/category.dart';
import 'package:aac_app/domain/entities/grammar_variation.dart';
import 'package:aac_app/domain/entities/word_type.dart';
import 'package:aac_app/services/audio_service.dart';
import 'package:aac_app/ui/providers/app_providers.dart';
import 'package:aac_app/ui/providers/sentence_provider.dart';
import 'package:aac_app/ui/providers/vocabulary_providers.dart';
import 'package:aac_app/ui/screens/main_aac_screen.dart';
import 'package:aac_app/ui/screens/widgets/core_word_grid.dart';
import 'package:aac_app/domain/services/az_word_forms.dart';
import 'package:aac_app/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAudio extends Mock implements AudioService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    if (Platform.environment['SESIM_SCREENSHOTS'] != '1') return;
    for (final (family, path) in [
      ('PreviewFont', '/System/Library/Fonts/Supplemental/Arial.ttf'),
      (
        'MaterialIcons',
        '/opt/homebrew/share/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      ),
    ]) {
      final data = await File(path).readAsBytes();
      final loader = FontLoader(family)
        ..addFont(Future.value(ByteData.sublistView(data)));
      await loader.load();
    }
  });
  final now = DateTime(2026, 1, 1);
  final category = Category(
    id: 'food',
    nameAz: 'Yemək',
    sortOrder: 0,
    isHidden: false,
    createdAt: now,
    updatedAt: now,
  );
  AacCard card(
    String id,
    String label,
    GrammarRole role,
    String? image, {
    String? audio,
  }) => AacCard(
    id: id,
    labelAz: label,
    categoryId: 'food',
    isHidden: false,
    sortOrder: 0,
    wordType: role == GrammarRole.verb ? WordType.verb : WordType.noun,
    grammarRole: role,
    imageUri: image,
    audioUri: audio,
    createdAt: now,
    updatedAt: now,
  );
  final core = [
    card('me', 'Mən', GrammarRole.subject, 'asset://symbols/people/me.png'),
    card(
      'want',
      'İstəyirəm',
      GrammarRole.verb,
      'asset://symbols/actions/want.png',
      audio: 'asset://audio/actions/want.wav',
    ),
    card(
      'give',
      'Ver',
      GrammarRole.verb,
      'asset://symbols/core/core-016-give.png',
    ),
    card('yes', 'Bəli', GrammarRole.social, 'asset://symbols/core/yes.png'),
    card('no', 'Xeyr', GrammarRole.social, 'asset://symbols/core/no.png'),
    card(
      'more',
      'Daha çox',
      GrammarRole.modifier,
      'asset://symbols/core/more.png',
    ),
  ];
  final fringe = [
    card(
      'apple',
      'Alma',
      GrammarRole.directObject,
      'asset://symbols/food/apple.png',
      audio: 'asset://audio/food/apple.wav',
    ),
    card(
      'bread',
      'Çörək',
      GrammarRole.directObject,
      'asset://symbols/food/bread.png',
    ),
    card(
      'water',
      'Su',
      GrammarRole.directObject,
      'asset://symbols/drinks/water.png',
    ),
  ];
  late MockAudio audio;
  setUp(() {
    audio = MockAudio();
    when(() => audio.play(any())).thenAnswer((_) async {});
    when(() => audio.playSequence(any())).thenAnswer((_) async {});
    when(() => audio.stop()).thenAnswer((_) async {});
  });

  Widget screen({
    double textScale = 1,
    ProviderContainer? container,
    bool feelings = false,
    List<GrammarVariation> forms = const [],
    bool actions = false,
    bool destinations = false,
    List<GrammarVariation> destinationForms = const [],
    List<GrammarVariation> actionForms = const [],
  }) {
    final scope = ProviderScope(
      overrides: [
        appSettingsProvider.overrideWith(
          (_) => Stream.value(AppSettings.defaults),
        ),
        visibleCategoriesProvider.overrideWith(
          (_) => Stream.value([
            feelings ? category.copyWith(nameAz: 'Hisslər') : category,
          ]),
        ),
        coreWordsL1Provider.overrideWith(
          (_) => Stream.value(
            actions
                ? [
                    ...core,
                    card(
                      'go',
                      'Get',
                      GrammarRole.verb,
                      'asset://symbols/actions/go.png',
                      audio: 'asset://audio/actions/go.wav',
                    ),
                  ]
                : core,
          ),
        ),
        categoryWordsL1Provider('food').overrideWith(
          (_) => Stream.value(
            feelings
                ? [
                    card(
                      'angry',
                      'Qəzəbli',
                      GrammarRole.modifier,
                      'asset://symbols/feelings/angry.png',
                      audio: 'asset://audio/feelings/angry.wav',
                    ).copyWith(wordType: WordType.adjective),
                  ]
                : destinations
                ? [
                    card(
                      'home',
                      'Ev',
                      GrammarRole.directObject,
                      'asset://symbols/places/home.png',
                      audio: 'asset://audio/places/home.wav',
                    ),
                  ]
                : fringe,
          ),
        ),
        wordVariationsProvider('angry').overrideWith((_) async => forms),
        wordVariationsProvider('go').overrideWith((_) async => actionForms),
        wordVariationsProvider(
          'home',
        ).overrideWith((_) async => destinationForms),
        wordVariationsProvider('want').overrideWith(
          (_) async => AzWordForms().generate(
            id: 'want',
            label: 'İstəyirəm',
            wordType: 'verb',
            rootForm: 'istəmək',
          ),
        ),
        wordVariationsProvider('apple').overrideWith(
          (_) async => AzWordForms().generate(
            id: 'apple',
            label: 'Alma',
            wordType: 'noun',
          ),
        ),
        categoryWordsL2Provider('food').overrideWith((_) => Stream.value([])),
        audioServiceProvider.overrideWithValue(audio),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: Platform.environment['SESIM_SCREENSHOTS'] == '1'
            ? AppTheme.lightTheme.copyWith(
                textTheme: AppTheme.lightTheme.textTheme.apply(
                  fontFamily: 'PreviewFont',
                ),
                appBarTheme: AppTheme.lightTheme.appBarTheme.copyWith(
                  titleTextStyle: AppTheme.lightTheme.appBarTheme.titleTextStyle
                      ?.copyWith(fontFamily: 'PreviewFont'),
                ),
              )
            : AppTheme.lightTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const RepaintBoundary(
          key: Key('preview'),
          child: MainAacScreen(),
        ),
      ),
    );
    return RepaintBoundary(key: const Key('previewApp'), child: scope);
  }

  Future<void> saveFormPreview(WidgetTester tester, String name) async {
    if (Platform.environment['SESIM_SCREENSHOTS'] != '1') return;
    await tester.runAsync(() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const Key('previewApp')),
      );
      final image = await boundary.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File(
        '/private/tmp/sesim-previews/$name.png',
      ).writeAsBytes(bytes!.buffer.asUint8List());
      image.dispose();
    });
  }

  for (final (name, size, scale) in [
    ('phone', const Size(390, 844), 1.0),
    ('small-phone', const Size(320, 568), 1.0),
    ('landscape', const Size(844, 390), 1.0),
    ('tablet', const Size(1024, 768), 1.0),
    ('large-text', const Size(390, 844), 1.5),
  ]) {
    testWidgets('board works on $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(screen(textScale: scale));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Səsləndir'), findsOneWidget);
      if (scale == 1) {
        expect(find.text('Daha çox'), findsOneWidget);
      }
      expect(find.text('Alma'), findsOneWidget);
      if (Platform.environment['SESIM_SCREENSHOTS'] == '1') {
        final context = tester.element(find.byType(MainAacScreen));
        await tester.runAsync(() async {
          for (final card in [...core, ...fringe].where((c) => c.hasImage)) {
            await precacheImage(
              AssetImage(card.imageUri!.replaceFirst('asset://', 'assets/')),
              context,
            );
          }
        });
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const Key('preview')),
          );
          final image = await boundary.toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await Directory(
            '/private/tmp/sesim-previews',
          ).create(recursive: true);
          await File(
            '/private/tmp/sesim-previews/$name.png',
          ).writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
      if (scale > 1) {
        await tester.drag(find.byType(CoreWordGrid), const Offset(0, -200));
        await tester.pumpAndSettle();
        expect(find.text('Daha çox'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('tap and speak preserve SOV audio order', (tester) async {
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();
    await tester.tap(find.text('İstəyirəm'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alma'));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(MainAacScreen));
    expect(
      ProviderScope.containerOf(
        context,
      ).read(sentenceNotifierProvider).displayText,
      'Alma İstəyirəm',
    );
    await tester.tap(find.text('Səsləndir'));
    await tester.pumpAndSettle();
    verify(
      () => audio.playSequence([
        'asset://audio/food/apple.wav',
        'asset://audio/actions/want.wav',
      ]),
    ).called(1);
  });

  testWidgets('missing audio gives a message and still adds the word', (
    tester,
  ) async {
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Çörək'));
    await tester.pump();
    expect(find.text('Səs yoxdur'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('adjective predicate is visible and bare audio cannot speak it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(screen(feelings: true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mən'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('qəzəbliyəm'));
    await tester.pumpAndSettle();
    expect(find.text('qəzəbliyəm'), findsOneWidget);
    final context = tester.element(find.byType(MainAacScreen));
    expect(
      ProviderScope.containerOf(
        context,
      ).read(sentenceNotifierProvider).displayText,
      'Mən qəzəbliyəm',
    );
    await tester.tap(find.text('Səsləndir'));
    await tester.pumpAndSettle();
    expect(find.text('Bu söz formasının səsi hələ yoxdur'), findsOneWidget);
    verifyNever(() => audio.playSequence(any()));
    expect(tester.takeException(), isNull);
    if (Platform.environment['SESIM_SCREENSHOTS'] == '1') {
      await tester.runAsync(
        () => precacheImage(
          const AssetImage('assets/symbols/feelings/angry.png'),
          context,
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const Key('preview')),
        );
        final image = await boundary.toImage();
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File(
          '/private/tmp/sesim-previews/agreement-phone.png',
        ).writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }
  });

  testWidgets('recorded person form is used for sentence playback', (
    tester,
  ) async {
    await tester.pumpWidget(
      screen(
        feelings: true,
        forms: const [
          GrammarVariation(
            id: 'angry-me',
            wordId: 'angry',
            form: 'qəzəbliyəm',
            label: 'mən',
            type: GrammarType.person,
            audioUri: 'asset://audio/elevenlabs/angry-me.mp3',
            sortOrder: 0,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mən'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('qəzəbliyəm'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Səsləndir'));
    await tester.pumpAndSettle();
    verify(
      () => audio.playSequence(['asset://audio/elevenlabs/angry-me.mp3']),
    ).called(1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'long press exposes grouped verb forms and selection uses the form',
    (tester) async {
      await tester.pumpWidget(screen());
      await tester.pumpAndSettle();
      await tester.longPress(find.text('İstəyirəm'));
      await tester.pumpAndSettle();
      expect(find.text('Zaman'), findsOneWidget);
      expect(find.text('Əmr'), findsOneWidget);
      await saveFormPreview(tester, 'verb-forms');
      await tester.tap(find.text('istəyirsən'));
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(MainAacScreen));
      expect(
        ProviderScope.containerOf(
          context,
        ).read(sentenceNotifierProvider).displayText,
        'istəyirsən',
      );
      await tester.tap(find.text('Səsləndir'));
      await tester.pumpAndSettle();
      expect(find.text('Bu söz formasının səsi hələ yoxdur'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('noun case selection carries the correct sentence role', (
    tester,
  ) async {
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Alma'));
    await tester.pumpAndSettle();
    expect(find.text('Hal'), findsOneWidget);
    expect(find.text('Mənsubiyyət'), findsOneWidget);
    await saveFormPreview(tester, 'noun-forms');
    await tester.ensureVisible(find.text('almaya'));
    await tester.tap(find.text('almaya'));
    await tester.pumpAndSettle();
    final state = ProviderScope.containerOf(
      tester.element(find.byType(MainAacScreen)),
    ).read(sentenceNotifierProvider);
    expect(state.displayText, 'almaya');
    expect(state.rawTokens.single.role, GrammarRole.indirectObject);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'subject changes command on the board and blocks mismatched command audio',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(screen(actions: true));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Get'));
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MainAacScreen)),
      );
      expect(container.read(sentenceNotifierProvider).displayText, 'Get');
      await tester.tap(find.text('Mən'));
      await tester.pumpAndSettle();
      expect(
        container.read(sentenceNotifierProvider).displayText,
        'Mən gedirəm',
      );
      await tester.tap(find.text('Səsləndir'));
      await tester.pumpAndSettle();
      verifyNever(() => audio.playSequence(any()));
      expect(find.text('Bu söz formasının səsi hələ yoxdur'), findsOneWidget);
      await tester.tap(find.byKey(const Key('sentence_bar_backspace')));
      await tester.pumpAndSettle();
      expect(container.read(sentenceNotifierProvider).displayText, 'Get');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'automatic statement uses its exact recording and leaves request nouns bare',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        screen(
          actions: true,
          actionForms: const [
            GrammarVariation(
              id: 'go-me',
              wordId: 'go',
              form: 'gedirəm',
              label: 'Mən',
              type: GrammarType.tense,
              audioUri: 'asset://audio/elevenlabs/gedirem.mp3',
              sortOrder: 0,
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mən'));
      await tester.pumpAndSettle();
      expect(find.text('gedirəm'), findsOneWidget);
      await tester.tap(find.text('gedirəm'));
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MainAacScreen)),
      );
      expect(
        container.read(sentenceNotifierProvider).displayText,
        'Mən gedirəm',
      );
      await tester.tap(find.text('Səsləndir'));
      await tester.pumpAndSettle();
      verify(
        () => audio.playSequence(['asset://audio/elevenlabs/gedirem.mp3']),
      ).called(1);
      await tester.tap(find.byKey(const Key('sentence_bar_clear')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mən'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Alma'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('istəyirəm'));
      await tester.pumpAndSettle();
      expect(
        container.read(sentenceNotifierProvider).displayText,
        'Mən Alma istəyirəm',
      );
      expect(
        container
            .read(sentenceNotifierProvider)
            .rawTokens
            .any((t) => t.text == 'Alma'),
        true,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('destination changes on the board and uses exact case audio', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      screen(
        actions: true,
        destinations: true,
        actionForms: const [
          GrammarVariation(
            id: 'go-me',
            wordId: 'go',
            form: 'gedirəm',
            label: 'Mən',
            type: GrammarType.tense,
            audioUri: 'gedirem.mp3',
            sortOrder: 0,
          ),
        ],
        destinationForms: const [
          GrammarVariation(
            id: 'home-to',
            wordId: 'home',
            form: 'evə',
            label: 'Hara?',
            type: GrammarType.case_,
            audioUri: 'eve.mp3',
            sortOrder: 0,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    for (final label in ['Mən', 'Ev', 'gedirəm']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MainAacScreen)),
    );
    expect(
      container.read(sentenceNotifierProvider).displayText,
      'Mən evə gedirəm',
    );
    await tester.tap(find.text('Səsləndir'));
    await tester.pumpAndSettle();
    verify(() => audio.playSequence(['eve.mp3', 'gedirem.mp3'])).called(1);
    await tester.tap(find.byKey(const Key('sentence_bar_backspace')));
    await tester.pumpAndSettle();
    expect(container.read(sentenceNotifierProvider).displayText, 'Mən Ev');
    await tester.tap(find.byKey(const Key('sentence_bar_clear')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mən'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('gedirəm'));
    await tester.pumpAndSettle();
    expect(find.text('evə'), findsOneWidget);
    await tester.tap(find.text('evə'));
    await tester.pumpAndSettle();
    expect(
      container.read(sentenceNotifierProvider).displayText,
      'Mən evə gedirəm',
    );
    expect(container.read(sentenceNotifierProvider).rawTokens.last.text, 'Ev');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'sentence playback failures are visible and reset the play button',
    (tester) async {
      when(
        () => audio.playSequence(any()),
      ).thenThrow(Exception('Audio blocked'));
      await tester.pumpWidget(screen());
      await tester.pumpAndSettle();
      await tester.tap(find.text('İstəyirəm'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Səsləndir'));
      await tester.pumpAndSettle();
      expect(find.text('Səs səsləndirilə bilmədi'), findsOneWidget);
      expect(find.text('Səsləndir'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
