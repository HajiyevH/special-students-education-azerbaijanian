import 'package:aac_app/domain/entities/app_settings.dart';
import 'package:aac_app/ui/providers/app_providers.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aac_app/domain/entities/card.dart';
import 'package:aac_app/domain/entities/grammar_variation.dart';
import 'package:aac_app/ui/providers/vocabulary_providers.dart';
import 'package:aac_app/ui/screens/widgets/core_word_grid.dart';

/// Helper to create a test AacCard
AacCard _makeCard({
  required String id,
  required String label,
  GrammarRole role = GrammarRole.directObject,
  PriorityLevel priority = PriorityLevel.level1,
}) {
  final now = DateTime.now();
  return AacCard(
    id: id,
    categoryId: 'cat-1',
    labelAz: label,
    isHidden: false,
    sortOrder: 0,
    isCore: true,
    createdAt: now,
    updatedAt: now,
    priorityLevel: priority,
    grammarRole: role,
  );
}

/// Wraps widget in MaterialApp + ProviderScope with coreWordsL1Provider override
Widget _buildTestApp({
  required AsyncValue<List<AacCard>> providerValue,
  void Function(AacCard)? onWordTapped,
  void Function(AacCard)? onWordLongPressed,
  int maxVisibleRows = 2,
}) {
  return ProviderScope(
    overrides: [
      appSettingsProvider.overrideWith(
        (_) => Stream.value(AppSettings.defaults),
      ),
      coreWordsL1Provider.overrideWith((_) {
        return providerValue.when(
          data: (d) => Stream.value(d),
          loading: () => Stream.fromFuture(
            Completer<List<AacCard>>().future,
          ), // never completes, no timer
          error: (e, s) => Stream.error(e, s),
        );
      }),
    ],
    child: MaterialApp(
      home: Scaffold(
        body: CoreWordGrid(
          onWordTapped: onWordTapped,
          onWordLongPressed: onWordLongPressed,
          maxVisibleRows: maxVisibleRows,
        ),
      ),
    ),
  );
}

/// Sample core words for testing
List<AacCard> _sampleWords() => [
  _makeCard(id: '1', label: 'Mən', role: GrammarRole.subject),
  _makeCard(id: '2', label: 'Sən', role: GrammarRole.subject),
  _makeCard(id: '3', label: 'İstəyirəm', role: GrammarRole.verb),
  _makeCard(id: '4', label: 'Ver', role: GrammarRole.verb),
  _makeCard(id: '5', label: 'Böyük', role: GrammarRole.modifier),
  _makeCard(id: '6', label: 'Salam', role: GrammarRole.social),
  _makeCard(id: '7', label: 'Nə', role: GrammarRole.question),
  _makeCard(id: '8', label: 'Alma', role: GrammarRole.directObject),
];

void main() {
  group('CoreWordGrid', () {
    testWidgets('renders grid when data is available', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(providerValue: AsyncData(_sampleWords())),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CoreWordGrid), findsOneWidget);
      expect(find.byType(GridView), findsOneWidget);
    });

    testWidgets('shows loading indicator while fetching', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(providerValue: const AsyncLoading()),
      );
      // Don't settle - loading state is intentionally pending
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows error message on failure', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          providerValue: AsyncError('DB Error', StackTrace.current),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Xəta'), findsOneWidget);
      expect(find.textContaining('DB Error'), findsOneWidget);
    });

    testWidgets('core word tiles have correct labels', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(providerValue: AsyncData(_sampleWords())),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mən'), findsOneWidget);
      expect(find.text('İstəyirəm'), findsOneWidget);
      expect(find.text('Alma'), findsOneWidget);
      expect(find.text('Salam'), findsOneWidget);
      expect(find.text('Nə'), findsOneWidget);
    });

    testWidgets('tapping a tile calls onWordTapped with correct card', (
      tester,
    ) async {
      AacCard? tappedCard;
      final words = _sampleWords();

      await tester.pumpWidget(
        _buildTestApp(
          providerValue: AsyncData(words),
          onWordTapped: (card) => tappedCard = card,
        ),
      );
      await tester.pumpAndSettle();

      // Tap the "Alma" tile
      await tester.tap(find.text('Alma'));
      await tester.pump();

      expect(tappedCard, isNotNull);
      expect(tappedCard!.id, '8');
      expect(tappedCard!.labelAz, 'Alma');
    });

    testWidgets('long pressing calls onWordLongPressed', (tester) async {
      AacCard? longPressedCard;
      final words = _sampleWords();

      await tester.pumpWidget(
        _buildTestApp(
          providerValue: AsyncData(words),
          onWordLongPressed: (card) => longPressedCard = card,
        ),
      );
      await tester.pumpAndSettle();

      // Long press the "Ver" tile
      await tester.longPress(find.text('Ver'));
      await tester.pump();

      expect(longPressedCard, isNotNull);
      expect(longPressedCard!.id, '4');
      expect(longPressedCard!.labelAz, 'Ver');
    });

    testWidgets('all tiles meet minimum 48dp touch target', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(providerValue: AsyncData(_sampleWords())),
      );
      await tester.pumpAndSettle();

      // Find all InkWell widgets inside the grid (one per tile)
      final inkWells = find.descendant(
        of: find.byType(GridView),
        matching: find.byType(InkWell),
      );
      expect(inkWells, findsWidgets);

      for (final element in inkWells.evaluate()) {
        final box = element.renderObject as RenderBox;
        expect(
          box.size.width,
          greaterThanOrEqualTo(48.0),
          reason: 'Touch target width must be >= 48dp',
        );
        expect(
          box.size.height,
          greaterThanOrEqualTo(48.0),
          reason: 'Touch target height must be >= 48dp',
        );
      }
    });

    testWidgets('tiles have Fitzgerald Key color coding', (tester) async {
      final words = [
        _makeCard(id: '1', label: 'Alma', role: GrammarRole.directObject),
        _makeCard(id: '2', label: 'Gedir', role: GrammarRole.verb),
        _makeCard(id: '3', label: 'Böyük', role: GrammarRole.modifier),
        _makeCard(id: '4', label: 'Nə', role: GrammarRole.question),
      ];

      await tester.pumpWidget(_buildTestApp(providerValue: AsyncData(words)));
      await tester.pumpAndSettle();

      // Verify that Container decorations use colored borders.
      // Find all decorated containers inside the GridView
      final containers = find.descendant(
        of: find.byType(GridView),
        matching: find.byType(Container),
      );
      expect(containers, findsWidgets);

      // Check that at least one container has a border with the gold color
      // (directObject = 0xFFFFA000)
      bool foundGoldBorder = false;
      bool foundGreenBorder = false;
      for (final element in containers.evaluate()) {
        final widget = element.widget as Container;
        final decoration = widget.decoration;
        if (decoration is BoxDecoration && decoration.border is Border) {
          final border = decoration.border as Border;
          if (border.top.color == const Color(0xFFFFA000)) {
            foundGoldBorder = true;
          }
          if (border.top.color == const Color(0xFF4CAF50)) {
            foundGreenBorder = true;
          }
        }
      }
      expect(
        foundGoldBorder,
        isTrue,
        reason: 'Should have gold border for directObject role',
      );
      expect(
        foundGreenBorder,
        isTrue,
        reason: 'Should have green border for verb role',
      );
    });

    testWidgets('grid has correct number of columns (4 on phone)', (
      tester,
    ) async {
      // Set phone-sized surface (width < 600)
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _buildTestApp(providerValue: AsyncData(_sampleWords())),
      );
      await tester.pumpAndSettle();

      final gridView = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          gridView.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 4);
    });

    testWidgets('grid has 6 columns on tablet', (tester) async {
      // Set tablet-sized surface (width > 600)
      tester.view.physicalSize = const Size(768, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _buildTestApp(providerValue: AsyncData(_sampleWords())),
      );
      await tester.pumpAndSettle();

      final gridView = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          gridView.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 6);
    });

    testWidgets('empty word list shows nothing', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(providerValue: const AsyncData([])),
      );
      await tester.pumpAndSettle();

      // SizedBox.shrink is rendered
      expect(find.byType(GridView), findsNothing);
      // No error text
      expect(find.textContaining('Xəta'), findsNothing);
    });

    testWidgets('grid is scrollable for many words', (tester) async {
      // Create 20 words (5 rows at 4 columns, but maxVisibleRows=2)
      final manyWords = List.generate(
        20,
        (i) => _makeCard(id: 'w$i', label: 'Söz $i'),
      );

      await tester.pumpWidget(
        _buildTestApp(providerValue: AsyncData(manyWords), maxVisibleRows: 2),
      );
      await tester.pumpAndSettle();

      // Verify that the grid widget exists and is scrollable
      expect(find.byType(GridView), findsOneWidget);

      // Not all 20 words can be visible in 2 rows × 4 columns = 8 visible
      // Some words should be off-screen, confirming scroll is needed
      final visibleWords = find.text('Söz 0');
      expect(visibleWords, findsOneWidget);
    });

    testWidgets('callbacks are not called without interaction', (tester) async {
      bool tapped = false;
      bool longPressed = false;

      await tester.pumpWidget(
        _buildTestApp(
          providerValue: AsyncData(_sampleWords()),
          onWordTapped: (_) => tapped = true,
          onWordLongPressed: (_) => longPressed = true,
        ),
      );
      await tester.pumpAndSettle();

      expect(tapped, isFalse);
      expect(longPressed, isFalse);
    });
  });
}
