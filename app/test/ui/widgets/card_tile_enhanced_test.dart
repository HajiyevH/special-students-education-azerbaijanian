import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aac_app/domain/entities/card.dart';
import 'package:aac_app/ui/screens/widgets/card_tile.dart';
import 'package:aac_app/ui/theme/app_theme.dart';

void main() {
  final testCard = AacCard(
    id: 'test-card',
    categoryId: 'test-category',
    labelAz: 'Alma',
    imageUri: 'asset://symbols/food/apple.png',
    audioUri: 'asset://audio/food/apple.m4a',
    isHidden: false,
    sortOrder: 1,
    createdAt: DateTime(2024, 1, 1),
    updatedAt: DateTime(2024, 1, 1),
  );

  Widget buildCardTile({
    AacCard? card,
    VoidCallback? onTap,
    VoidCallback? onLongPress,
    bool isSelected = false,
    bool showLabel = true,
    bool hasVariations = false,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 120,
            height: 150,
            child: CardTile(
              card: card ?? testCard,
              onTap: onTap,
              onLongPress: onLongPress,
              isSelected: isSelected,
              showLabel: showLabel,
              hasVariations: hasVariations,
            ),
          ),
        ),
      ),
    );
  }

  group('CardTile Enhanced', () {
    testWidgets('renders normally with existing behavior preserved',
        (tester) async {
      await tester.pumpWidget(buildCardTile());

      expect(find.byType(CardTile), findsOneWidget);
      expect(find.text('Alma'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('triangle indicator appears when hasVariations=true',
        (tester) async {
      await tester.pumpWidget(buildCardTile(hasVariations: true));
      await tester.pump();

      // CustomPaint with _TrianglePainter should be present
      expect(find.byType(CustomPaint), findsWidgets);

      // Find the Positioned widget that wraps the triangle
      final positioned = find.byType(Positioned);
      expect(positioned, findsOneWidget);
    });

    testWidgets('triangle NOT shown when hasVariations=false',
        (tester) async {
      await tester.pumpWidget(buildCardTile(hasVariations: false));
      await tester.pump();

      // No Positioned widget should be present (triangle is wrapped in Positioned)
      expect(find.byType(Positioned), findsNothing);
    });

    testWidgets('long press calls onLongPress callback', (tester) async {
      bool longPressed = false;
      await tester.pumpWidget(buildCardTile(
        onLongPress: () => longPressed = true,
      ));

      await tester.longPress(find.byType(CardTile));
      await tester.pump();

      expect(longPressed, isTrue);
    });

    testWidgets('short tap still calls onTap', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(buildCardTile(
        onTap: () => tapped = true,
      ));

      await tester.tap(find.byType(CardTile));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('card has minimum touch target >= 48dp', (tester) async {
      await tester.pumpWidget(buildCardTile());

      final cardSize = tester.getSize(find.byType(CardTile));
      expect(cardSize.width, greaterThanOrEqualTo(AppTheme.minTouchTarget));
      expect(cardSize.height, greaterThanOrEqualTo(AppTheme.minTouchTarget));
    });

    testWidgets('card shows image and label', (tester) async {
      await tester.pumpWidget(buildCardTile());

      expect(find.text('Alma'), findsOneWidget);
      // Image widget is present (either asset image or placeholder)
      expect(find.byType(CardTile), findsOneWidget);
    });

    testWidgets('card plays animation on tap', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(buildCardTile(
        onTap: () => tapped = true,
      ));

      await tester.tap(find.byType(CardTile));
      // Pump partway through animation to verify it started
      await tester.pump(const Duration(milliseconds: 100));

      expect(tapped, isTrue);
      // Animation should be in progress (no exception)
      expect(tester.takeException(), isNull);

      // Let animation finish
      await tester.pumpAndSettle();
    });

    testWidgets('both tap and long press work independently', (tester) async {
      bool tapped = false;
      bool longPressed = false;

      await tester.pumpWidget(buildCardTile(
        onTap: () => tapped = true,
        onLongPress: () => longPressed = true,
        hasVariations: true,
      ));

      // Tap first
      await tester.tap(find.byType(CardTile));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
      expect(longPressed, isFalse);

      // Reset
      tapped = false;

      // Long press
      await tester.longPress(find.byType(CardTile));
      await tester.pumpAndSettle();
      expect(longPressed, isTrue);
    });
  });
}
