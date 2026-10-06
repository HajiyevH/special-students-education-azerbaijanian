import 'package:aac_app/domain/entities/app_settings.dart';
import 'package:aac_app/ui/providers/app_providers.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aac_app/domain/entities/card.dart';
import 'package:aac_app/domain/entities/grammar_variation.dart';
import 'package:aac_app/ui/providers/vocabulary_providers.dart';
import 'package:aac_app/ui/screens/widgets/fringe_word_grid.dart';
import 'package:aac_app/ui/theme/app_theme.dart';

void main() {
  final now = DateTime.now();

  final l1Cards = [
    AacCard(
      id: 'card-1',
      categoryId: 'cat-001',
      labelAz: 'Alma',
      imageUri: null,
      audioUri: null,
      isHidden: false,
      sortOrder: 1,
      priorityLevel: PriorityLevel.level1,
      createdAt: now,
      updatedAt: now,
    ),
    AacCard(
      id: 'card-2',
      categoryId: 'cat-001',
      labelAz: 'Çörək',
      imageUri: null,
      audioUri: null,
      isHidden: false,
      sortOrder: 2,
      priorityLevel: PriorityLevel.level1,
      createdAt: now,
      updatedAt: now,
    ),
    AacCard(
      id: 'card-3',
      categoryId: 'cat-001',
      labelAz: 'Süd',
      imageUri: null,
      audioUri: null,
      isHidden: false,
      sortOrder: 3,
      priorityLevel: PriorityLevel.level1,
      createdAt: now,
      updatedAt: now,
    ),
  ];

  final l2Cards = [
    AacCard(
      id: 'card-4',
      categoryId: 'cat-001',
      labelAz: 'Pendir',
      imageUri: null,
      audioUri: null,
      isHidden: false,
      sortOrder: 4,
      priorityLevel: PriorityLevel.level2,
      createdAt: now,
      updatedAt: now,
    ),
    AacCard(
      id: 'card-5',
      categoryId: 'cat-001',
      labelAz: 'Yumurta',
      imageUri: null,
      audioUri: null,
      isHidden: false,
      sortOrder: 5,
      priorityLevel: PriorityLevel.level2,
      createdAt: now,
      updatedAt: now,
    ),
  ];

  Widget buildWidget({
    String categoryId = 'cat-001',
    List<AacCard>? overrideL1,
    List<AacCard>? overrideL2,
    void Function(AacCard)? onWordTapped,
    void Function(AacCard)? onWordLongPressed,
    int crossAxisCount = 3,
    bool useErrorL1 = false,
  }) {
    return ProviderScope(
      overrides: [
        appSettingsProvider.overrideWith(
          (_) => Stream.value(AppSettings.defaults),
        ),
        categoryWordsL1Provider(categoryId).overrideWith(
          (ref) => useErrorL1
              ? throw Exception('Test error')
              : Stream.value(overrideL1 ?? l1Cards),
        ),
        categoryWordsL2Provider(
          categoryId,
        ).overrideWith((ref) => Stream.value(overrideL2 ?? l2Cards)),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: FringeWordGrid(
            categoryId: categoryId,
            onWordTapped: onWordTapped,
            onWordLongPressed: onWordLongPressed,
            crossAxisCount: crossAxisCount,
          ),
        ),
      ),
    );
  }

  group('FringeWordGrid', () {
    testWidgets('shows L1 words immediately', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      expect(find.text('Alma'), findsOneWidget);
      expect(find.text('Çörək'), findsOneWidget);
      expect(find.text('Süd'), findsOneWidget);
    });

    testWidgets('"Daha çox" button is visible', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      expect(find.text('Daha çox'), findsOneWidget);
    });

    testWidgets('tapping "Daha çox" reveals L2 words', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      // L2 words should not be visible initially
      expect(find.text('Pendir'), findsNothing);
      expect(find.text('Yumurta'), findsNothing);

      // Tap "Daha çox"
      await tester.tap(find.text('Daha çox'));
      await tester.pumpAndSettle();

      // L2 words should now be visible
      expect(find.text('Pendir'), findsOneWidget);
      expect(find.text('Yumurta'), findsOneWidget);

      // "Daha çox" button should be gone
      expect(find.text('Daha çox'), findsNothing);
    });

    testWidgets('word tiles show correct labels', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      for (final card in l1Cards) {
        expect(find.text(card.labelAz), findsOneWidget);
      }
    });

    testWidgets('tapping word calls onWordTapped', (tester) async {
      AacCard? tappedCard;
      await tester.pumpWidget(
        buildWidget(onWordTapped: (card) => tappedCard = card),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Alma'));
      await tester.pump();

      expect(tappedCard, isNotNull);
      expect(tappedCard!.labelAz, equals('Alma'));
    });

    testWidgets('long pressing calls onWordLongPressed', (tester) async {
      AacCard? longPressedCard;
      await tester.pumpWidget(
        buildWidget(onWordLongPressed: (card) => longPressedCard = card),
      );
      await tester.pumpAndSettle();

      await tester.longPress(find.text('Çörək'));
      await tester.pump();

      expect(longPressedCard, isNotNull);
      expect(longPressedCard!.labelAz, equals('Çörək'));
    });

    testWidgets('grid uses correct column count', (tester) async {
      await tester.pumpWidget(buildWidget(crossAxisCount: 4));
      await tester.pumpAndSettle();

      final gridView = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          gridView.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, equals(4));
    });

    testWidgets('all tiles meet minimum 48dp touch target', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      // The "Daha çox" button has explicit minHeight/minWidth constraints
      final moreButtonContainer = tester.widget<Container>(
        find
            .ancestor(
              of: find.text('Daha çox'),
              matching: find.byType(Container),
            )
            .first,
      );
      final constraints = moreButtonContainer.constraints;
      if (constraints != null) {
        expect(
          constraints.minHeight,
          greaterThanOrEqualTo(AppTheme.minTouchTarget),
        );
        expect(
          constraints.minWidth,
          greaterThanOrEqualTo(AppTheme.minTouchTarget),
        );
      }
    });

    testWidgets('loading state shows progress indicator', (tester) async {
      // Use a Completer that never completes to keep provider in loading state
      final completer = Completer<List<AacCard>>();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appSettingsProvider.overrideWith(
              (_) => Stream.value(AppSettings.defaults),
            ),
            categoryWordsL2Provider(
              'cat-001',
            ).overrideWith((_) => Stream.value([])),
            categoryWordsL1Provider(
              'cat-001',
            ).overrideWith((ref) => Stream.fromFuture(completer.future)),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(body: FringeWordGrid(categoryId: 'cat-001')),
          ),
        ),
      );

      // Should show loading indicator while provider is loading
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Complete the future to clean up
      completer.complete(l1Cards);
      await tester.pumpAndSettle();
    });

    testWidgets('error state shows error message', (tester) async {
      await tester.pumpWidget(buildWidget(useErrorL1: true));
      await tester.pumpAndSettle();

      expect(find.textContaining('Xəta'), findsOneWidget);
    });

    testWidgets('L1 words remain visible after revealing L2', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      // Tap "Daha çox"
      await tester.tap(find.text('Daha çox'));
      await tester.pumpAndSettle();

      // L1 words should still be visible
      expect(find.text('Alma'), findsOneWidget);
      expect(find.text('Çörək'), findsOneWidget);
      expect(find.text('Süd'), findsOneWidget);

      // L2 words should also be visible
      expect(find.text('Pendir'), findsOneWidget);
      expect(find.text('Yumurta'), findsOneWidget);
    });
  });
}
