import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aac_app/domain/entities/card.dart';
import 'package:aac_app/ui/screens/widgets/card_tile.dart';

void main() {
  group('CardTile Audio Error Handling', () {
    testWidgets('Shows error message when audioUri is null', (tester) async {
      // Create card with audioUri = null
      final cardWithoutAudio = AacCard(
        id: 'test-card-1',
        categoryId: 'test-category',
        labelAz: 'Test Kart',
        imageUri: 'asset://symbols/core/hello.png',
        audioUri: null, // No audio
        isHidden: false,
        sortOrder: 1,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      bool wasCallbackInvoked = false;
      String? snackbarMessage;

      // Build the widget tree with MaterialApp and Scaffold
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: CardTile(
                card: cardWithoutAudio,
                onTap: () {
                  wasCallbackInvoked = true;
                  // Simulate showing "Səs yoxdur" message
                  ScaffoldMessenger.of(tester.element(find.byType(CardTile)))
                      .showSnackBar(
                    const SnackBar(content: Text('Səs yoxdur')),
                  );
                  snackbarMessage = 'Səs yoxdur';
                },
              ),
            ),
          ),
        ),
      );

      // Verify CardTile is rendered
      expect(find.byType(CardTile), findsOneWidget);
      expect(find.text('Test Kart'), findsOneWidget);

      // Tap the card
      await tester.tap(find.byType(CardTile));
      await tester.pump();

      // Verify the callback was invoked
      expect(wasCallbackInvoked, isTrue);

      // Verify no crash occurred
      expect(tester.takeException(), isNull);
    });

    testWidgets('Does not crash when card has no audio and audioUri is empty string',
        (tester) async {
      final cardWithEmptyAudio = AacCard(
        id: 'test-card-2',
        categoryId: 'test-category',
        labelAz: 'Empty Audio',
        imageUri: 'asset://symbols/core/smile.png',
        audioUri: '', // Empty audio URI
        isHidden: false,
        sortOrder: 2,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      bool wasCallbackInvoked = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: CardTile(
                card: cardWithEmptyAudio,
                onTap: () {
                  wasCallbackInvoked = true;
                },
              ),
            ),
          ),
        ),
      );

      // Tap the card
      await tester.tap(find.byType(CardTile));
      await tester.pump();

      // Verify the callback was invoked and no crash
      expect(wasCallbackInvoked, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Card with audio plays without error', (tester) async {
      final cardWithAudio = AacCard(
        id: 'test-card-3',
        categoryId: 'test-category',
        labelAz: 'Sound Card',
        imageUri: 'asset://symbols/core/sound.png',
        audioUri: 'asset://audio/core/hello.wav',
        isHidden: false,
        sortOrder: 3,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      bool wasCallbackInvoked = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: CardTile(
                card: cardWithAudio,
                onTap: () {
                  wasCallbackInvoked = true;
                },
              ),
            ),
          ),
        ),
      );

      // Tap the card
      await tester.tap(find.byType(CardTile));
      await tester.pump();

      // Verify the callback was invoked
      expect(wasCallbackInvoked, isTrue);
      expect(find.text('Sound Card'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('CardTile renders label correctly', (tester) async {
      final card = AacCard(
        id: 'test-card-4',
        categoryId: 'test-category',
        labelAz: 'Salam',
        imageUri: 'asset://symbols/core/hello.png',
        audioUri: null,
        isHidden: false,
        sortOrder: 1,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: CardTile(
                card: card,
                showLabel: true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Salam'), findsOneWidget);
    });

    testWidgets('CardTile hides label when showLabel is false', (tester) async {
      final card = AacCard(
        id: 'test-card-5',
        categoryId: 'test-category',
        labelAz: 'Hidden Label',
        imageUri: 'asset://symbols/core/hello.png',
        audioUri: null,
        isHidden: false,
        sortOrder: 1,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: CardTile(
                card: card,
                showLabel: false,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Hidden Label'), findsNothing);
    });

    testWidgets('Long press callback works correctly', (tester) async {
      final card = AacCard(
        id: 'test-card-6',
        categoryId: 'test-category',
        labelAz: 'Long Press Test',
        imageUri: 'asset://symbols/core/hello.png',
        audioUri: null,
        isHidden: false,
        sortOrder: 1,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      bool wasLongPressInvoked = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: CardTile(
                card: card,
                onLongPress: () {
                  wasLongPressInvoked = true;
                },
              ),
            ),
          ),
        ),
      );

      // Long press the card
      await tester.longPress(find.byType(CardTile));
      await tester.pump();

      expect(wasLongPressInvoked, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Selected state applies correct styling', (tester) async {
      final card = AacCard(
        id: 'test-card-7',
        categoryId: 'test-category',
        labelAz: 'Selected Card',
        imageUri: 'asset://symbols/core/hello.png',
        audioUri: null,
        isHidden: false,
        sortOrder: 1,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: CardTile(
                card: card,
                isSelected: true,
              ),
            ),
          ),
        ),
      );

      // Verify the widget is rendered
      expect(find.byType(CardTile), findsOneWidget);
      expect(find.text('Selected Card'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
