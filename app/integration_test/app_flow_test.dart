import 'package:aac_app/main.dart' as app;
import 'package:aac_app/ui/providers/app_providers.dart';
import 'package:aac_app/ui/providers/sentence_provider.dart';
import 'package:aac_app/ui/screens/main_aac_screen.dart';
import 'package:aac_app/ui/screens/widgets/card_tile.dart';
import 'package:aac_app/ui/screens/widgets/grammar_popup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Android phone: vocabulary, SOV, forms, sound, undo and settings',
    (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(find.byType(MainAacScreen), findsOneWidget);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MainAacScreen)),
      );
      container.read(sentenceNotifierProvider.notifier).clear();
      await tester.pumpAndSettle();

      Future<void> screenshot(String name) async {
        await binding.convertFlutterSurfaceToImage();
        await tester.pumpAndSettle();
        await binding.takeScreenshot(name);
      }

      Finder card(String label) => find.byWidgetPredicate(
        (widget) =>
            widget is CardTile &&
            (widget.displayLabel ?? widget.card.labelAz) == label,
      );
      Future<void> tapCard(String label) async {
        final tile = card(label);
        expect(tile, findsOneWidget);
        await tester.ensureVisible(tile);
        await tester.tap(tile);
        await tester.pumpAndSettle();
      }

      await screenshot('01-board');
      await tapCard('Mən');
      expect(card('gedirəm'), findsOneWidget);
      await tapCard('gedirəm');
      await tester.tap(find.byTooltip('Bütün kateqoriyalar'));
      await tester.pumpAndSettle();
      for (final name in [
        'Yemək',
        'İçkilər',
        'Oyuncaqlar',
        'Hərəkətlər',
        'Hisslər',
        'İnsanlar',
        'Yerlər',
      ]) {
        expect(
          find.descendant(
            of: find.byType(SimpleDialog),
            matching: find.text(name),
          ),
          findsOneWidget,
        );
      }
      await screenshot('02-categories');
      await tester.tap(
        find.descendant(
          of: find.byType(SimpleDialog),
          matching: find.text('Yerlər'),
        ),
      );
      await tester.pumpAndSettle();
      await tapCard('evə');
      expect(
        container.read(sentenceNotifierProvider).displayText,
        'Mən evə gedirəm',
      );
      final sequence = container
          .read(sentenceNotifierProvider.notifier)
          .getAudioSequence();
      expect(sequence, hasLength(3));
      expect(sequence.every((uri) => uri.isNotEmpty), isTrue);
      await screenshot('03-sentence');

      // Exercise the actual button and native player, not a mocked audio service.
      await tester.tap(find.byKey(const Key('sentence_bar_speak')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byTooltip('Dayandır'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      final audio = container.read(audioServiceProvider);
      for (
        var i = 0;
        i < 150 && find.byTooltip('Dayandır').evaluate().isNotEmpty;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byTooltip('Səsləndir'), findsOneWidget);
      expect(find.text('Səs səsləndirilə bilmədi'), findsNothing);
      expect(find.text('Səs yoxdur'), findsNothing);
      expect(find.text('Bu söz formasının səsi hələ yoxdur'), findsNothing);
      expect(audio.isPlaying, isFalse);

      await tester.longPress(card('Ev'));
      await tester.pumpAndSettle();
      expect(find.byType(GrammarPopup), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(GrammarPopup),
          matching: find.text('evə'),
        ),
        findsOneWidget,
      );
      await screenshot('04-noun-forms');
      await tester.tap(find.byTooltip('Bağla'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sentence_bar_backspace')));
      await tester.pumpAndSettle();
      expect(
        container.read(sentenceNotifierProvider).displayText,
        'Mən gedirəm',
      );
      expect(card('evə'), findsOneWidget);
      await tester.tap(find.byKey(const Key('sentence_bar_clear')));
      await tester.pumpAndSettle();
      expect(container.read(sentenceNotifierProvider).isEmpty, isTrue);
      expect(card('Get'), findsOneWidget);

      await tester.longPress(card('Get'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(GrammarPopup),
          matching: find.text('gedirəm'),
        ),
        findsOneWidget,
      );
      await screenshot('05-verb-forms');
      await tester.tap(find.byTooltip('Bağla'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.settings));
      await tester.pumpAndSettle();
      expect(find.text('İdarəetmə'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    timeout: const Timeout(Duration(minutes: 4)),
  );
}
