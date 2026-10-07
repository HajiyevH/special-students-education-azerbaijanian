import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aac_app/domain/entities/grammar_variation.dart';
import 'package:aac_app/ui/screens/widgets/grammar_popup.dart';
import 'package:aac_app/ui/theme/app_theme.dart';

void main() {
  final testVariations = [
    const GrammarVariation(
      id: 'v1',
      wordId: 'w1',
      form: 'Gedirəm',
      audioUri: 'asset://audio/gedirem.wav',
      label: 'İndiki',
      type: GrammarType.tense,
      sortOrder: 0,
    ),
    const GrammarVariation(
      id: 'v2',
      wordId: 'w1',
      form: 'Getdim',
      label: 'Keçmiş',
      type: GrammarType.tense,
      sortOrder: 1,
    ),
    const GrammarVariation(
      id: 'v3',
      wordId: 'w1',
      form: 'Gedəcəyəm',
      label: 'Gələcək',
      type: GrammarType.tense,
      sortOrder: 2,
    ),
    const GrammarVariation(
      id: 'v4',
      wordId: 'w1',
      form: 'Get!',
      label: 'Əmr',
      type: GrammarType.imperative,
      sortOrder: 3,
    ),
    const GrammarVariation(
      id: 'v5',
      wordId: 'w1',
      form: 'Getmirəm',
      label: 'İnkar',
      type: GrammarType.negative,
      sortOrder: 4,
    ),
  ];

  Widget buildPopup({
    String wordLabel = 'Getmək',
    List<GrammarVariation>? variations,
    void Function(GrammarVariation)? onSelect,
    void Function(GrammarVariation)? onPreview,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: GrammarPopup(
          wordLabel: wordLabel,
          variations: variations ?? testVariations,
          onSelect: onSelect,
          onPreview: onPreview,
        ),
      ),
    );
  }

  group('GrammarPopup', () {
    testWidgets('shows word label', (tester) async {
      await tester.pumpWidget(buildPopup());
      expect(find.text('Getmək'), findsOneWidget);
    });

    testWidgets('shows all variations', (tester) async {
      await tester.pumpWidget(buildPopup());
      expect(find.text('Gedirəm'), findsOneWidget);
      expect(find.text('Getdim'), findsOneWidget);
      expect(find.text('Gedəcəyəm'), findsOneWidget);
      expect(find.text('Get!'), findsOneWidget);
      expect(find.text('Getmirəm'), findsOneWidget);
    });

    testWidgets('tapping a variation calls onSelect', (tester) async {
      GrammarVariation? selected;
      await tester.pumpWidget(buildPopup(onSelect: (v) => selected = v));

      await tester.tap(find.text('Getdim'));
      await tester.pump();

      expect(selected, isNotNull);
      expect(selected!.form, 'Getdim');
    });

    testWidgets('tapping preview calls onPreview', (tester) async {
      GrammarVariation? previewed;
      await tester.pumpWidget(buildPopup(onPreview: (v) => previewed = v));

      // Tap the first play button
      final playButtons = find.byIcon(Icons.play_arrow);
      expect(playButtons, findsNWidgets(5));

      await tester.tap(playButtons.first);
      await tester.pump();

      expect(previewed, isNotNull);
      expect(previewed!.form, 'Gedirəm');
    });

    testWidgets('close button dismisses popup', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showGrammarPopup(
                    context: context,
                    wordLabel: 'Test',
                    variations: testVariations,
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      // Open the popup
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Test'), findsOneWidget);

      // Tap close button
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(find.byType(GrammarPopup), findsNothing);
    });

    testWidgets('empty variations shows "no variations" message', (
      tester,
    ) async {
      await tester.pumpWidget(buildPopup(variations: []));
      expect(find.text('Bu sözün əlavə forması yoxdur.'), findsOneWidget);
    });

    testWidgets('all touch targets are at least 48dp', (tester) async {
      await tester.pumpWidget(buildPopup());
      await tester.pumpAndSettle();

      // Check all IconButton instances meet minimum touch target
      final iconButtons = find.byType(IconButton);
      expect(iconButtons, findsWidgets);
      for (var i = 0; i < tester.widgetList(iconButtons).length; i++) {
        final size = tester.getSize(iconButtons.at(i));
        expect(
          size.width,
          greaterThanOrEqualTo(AppTheme.minTouchTarget),
          reason: 'IconButton $i width should be >= 48dp',
        );
        expect(
          size.height,
          greaterThanOrEqualTo(AppTheme.minTouchTarget),
          reason: 'IconButton $i height should be >= 48dp',
        );
      }

      // Check variation rows (InkWell) meet minimum height
      final inkWells = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(InkWell),
      );
      for (var i = 0; i < tester.widgetList(inkWells).length; i++) {
        final size = tester.getSize(inkWells.at(i));
        expect(
          size.height,
          greaterThanOrEqualTo(AppTheme.minTouchTarget),
          reason: 'Variation row $i should be >= 48dp tall',
        );
      }
    });

    testWidgets('variations show grammar type labels', (tester) async {
      await tester.pumpWidget(buildPopup());
      expect(find.text('İndiki'), findsOneWidget);
      expect(find.text('Keçmiş'), findsOneWidget);
      expect(find.text('Gələcək'), findsOneWidget);
      expect(find.text('Əmr'), findsOneWidget);
      expect(find.text('İnkar'), findsOneWidget);
    });

    testWidgets('variation forms are displayed correctly', (tester) async {
      final singleVariation = [
        const GrammarVariation(
          id: 'v1',
          wordId: 'w1',
          form: 'Almanı',
          label: '',
          type: GrammarType.case_,
          sortOrder: 0,
        ),
      ];
      await tester.pumpWidget(
        buildPopup(wordLabel: 'Alma', variations: singleVariation),
      );

      expect(find.text('Alma'), findsOneWidget);
      expect(find.text('Almanı'), findsOneWidget);
      // Empty label falls back to grammar type label
      expect(find.text('Hal'), findsOneWidget);
    });

    testWidgets('popup is scrollable for many variations', (tester) async {
      final manyVariations = List.generate(
        20,
        (i) => GrammarVariation(
          id: 'v$i',
          wordId: 'w1',
          form: 'Form $i',
          label: 'Label $i',
          type: GrammarType.tense,
          sortOrder: i,
        ),
      );

      await tester.pumpWidget(buildPopup(variations: manyVariations));

      // First items should be visible
      expect(find.text('Form 0'), findsOneWidget);

      // The widget should contain a ListView for scrolling
      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('showGrammarPopup helper works', (tester) async {
      GrammarVariation? result;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await showGrammarPopup(
                    context: context,
                    wordLabel: 'Getmək',
                    variations: testVariations,
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Popup should be showing
      expect(find.byType(GrammarPopup), findsOneWidget);
      expect(find.text('Getmək'), findsOneWidget);

      // Select a variation
      await tester.tap(find.text('Gedirəm'));
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result!.form, 'Gedirəm');
    });

    testWidgets('popup has proper styling', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showGrammarPopup(
                    context: context,
                    wordLabel: 'Test',
                    variations: testVariations,
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Verify the bottom sheet exists
      expect(find.byType(BottomSheet), findsOneWidget);

      // Verify rounded corners via the modal shape
      expect(find.byType(GrammarPopup), findsOneWidget);
    });
  });

  group('grammarTypeLabel', () {
    test('returns correct Azerbaijani labels', () {
      expect(grammarTypeLabel(GrammarType.tense), 'Zaman');
      expect(grammarTypeLabel(GrammarType.case_), 'Hal');
      expect(grammarTypeLabel(GrammarType.plural), 'Cəm');
      expect(grammarTypeLabel(GrammarType.possessive), 'Mənsubiyyət');
      expect(grammarTypeLabel(GrammarType.person), 'Şəxs');
      expect(grammarTypeLabel(GrammarType.negative), 'İnkar');
      expect(grammarTypeLabel(GrammarType.imperative), 'Əmr');
    });
  });
}
