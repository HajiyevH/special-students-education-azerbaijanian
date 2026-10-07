import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aac_app/domain/entities/category.dart';
import 'package:aac_app/ui/screens/widgets/category_tab_bar.dart';
import 'package:aac_app/ui/theme/app_theme.dart';

void main() {
  final now = DateTime.now();

  final testCategories = [
    Category(
      id: 'cat-001-food',
      nameAz: 'Yemək',
      sortOrder: 1,
      isHidden: false,
      createdAt: now,
      updatedAt: now,
    ),
    Category(
      id: 'cat-002-drinks',
      nameAz: 'İçkilər',
      sortOrder: 2,
      isHidden: false,
      createdAt: now,
      updatedAt: now,
    ),
    Category(
      id: 'cat-003-toys',
      nameAz: 'Oyuncaqlar',
      sortOrder: 3,
      isHidden: false,
      createdAt: now,
      updatedAt: now,
    ),
  ];

  Widget buildWidget({
    List<Category>? categories,
    String? selectedCategoryId,
    void Function(Category)? onCategorySelected,
  }) {
    return ProviderScope(
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: CategoryTabBar(
            categories: categories ?? testCategories,
            selectedCategoryId: selectedCategoryId,
            onCategorySelected: onCategorySelected,
          ),
        ),
      ),
    );
  }

  group('CategoryTabBar', () {
    testWidgets('renders all category tabs', (tester) async {
      await tester.pumpWidget(buildWidget());

      expect(find.text('Yemək'), findsOneWidget);
      expect(find.text('İçkilər'), findsOneWidget);
      expect(find.text('Oyuncaqlar'), findsOneWidget);
    });

    testWidgets('category menu reaches offscreen places on a phone', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final places = Category(
        id: 'cat-007-places',
        nameAz: 'Yerlər',
        sortOrder: 7,
        isHidden: false,
        createdAt: now,
        updatedAt: now,
      );
      Category? selected;
      await tester.pumpWidget(
        buildWidget(
          categories: [...testCategories, places],
          onCategorySelected: (category) => selected = category,
        ),
      );
      await tester.tap(find.byTooltip('Bütün kateqoriyalar'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(SimpleDialog),
          matching: find.text('Yerlər'),
        ),
      );
      await tester.pumpAndSettle();
      expect(selected, places);
      expect(find.byType(SimpleDialog), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('selected tab is highlighted with primary color', (
      tester,
    ) async {
      await tester.pumpWidget(buildWidget(selectedCategoryId: 'cat-001-food'));

      // Find the selected tab container with primary color background
      final selectedContainer = tester.widget<Container>(
        find
            .ancestor(of: find.text('Yemək'), matching: find.byType(Container))
            .first,
      );
      final decoration = selectedContainer.decoration as BoxDecoration;
      expect(decoration.color, equals(AppTheme.primaryColor));
    });

    testWidgets('tapping tab calls onCategorySelected', (tester) async {
      Category? tappedCategory;
      await tester.pumpWidget(
        buildWidget(onCategorySelected: (cat) => tappedCategory = cat),
      );

      await tester.tap(find.text('İçkilər'));
      await tester.pump();

      expect(tappedCategory, isNotNull);
      expect(tappedCategory!.id, equals('cat-002-drinks'));
    });

    testWidgets('tabs are horizontally scrollable', (tester) async {
      // Create many categories to force scrolling
      final manyCategories = List.generate(
        20,
        (i) => Category(
          id: 'cat-$i',
          nameAz: 'Kateqoriya $i',
          sortOrder: i,
          isHidden: false,
          createdAt: now,
          updatedAt: now,
        ),
      );

      await tester.pumpWidget(buildWidget(categories: manyCategories));

      // ListView should be present and scrollable
      final listView = tester.widget<ListView>(find.byType(ListView));
      expect(listView.scrollDirection, equals(Axis.horizontal));
    });

    testWidgets('all tabs meet minimum 48dp height', (tester) async {
      await tester.pumpWidget(buildWidget());

      final sizedBox = tester.widget<SizedBox>(find.byType(SizedBox).first);
      expect(sizedBox.height, greaterThanOrEqualTo(AppTheme.minTouchTarget));
    });

    testWidgets('shows category name in each tab', (tester) async {
      await tester.pumpWidget(buildWidget());

      for (final category in testCategories) {
        expect(find.text(category.nameAz), findsOneWidget);
      }
    });

    testWidgets('empty categories shows nothing', (tester) async {
      await tester.pumpWidget(buildWidget(categories: []));

      expect(find.byType(ListView), findsNothing);
      expect(find.byType(SizedBox), findsOneWidget);
    });

    testWidgets('tab switching works correctly', (tester) async {
      Category? selectedCategory;

      await tester.pumpWidget(
        buildWidget(
          selectedCategoryId: 'cat-001-food',
          onCategorySelected: (cat) => selectedCategory = cat,
        ),
      );

      // Initially first tab is selected
      final firstContainer = tester.widget<Container>(
        find
            .ancestor(of: find.text('Yemək'), matching: find.byType(Container))
            .first,
      );
      final firstDecoration = firstContainer.decoration as BoxDecoration;
      expect(firstDecoration.color, equals(AppTheme.primaryColor));

      // Tap the second tab
      await tester.tap(find.text('İçkilər'));
      await tester.pump();

      expect(selectedCategory, isNotNull);
      expect(selectedCategory!.id, equals('cat-002-drinks'));
    });

    testWidgets('shows category icon for each tab', (tester) async {
      await tester.pumpWidget(buildWidget());

      // Each tab should have an Icon widget
      expect(find.byType(Icon), findsNWidgets(testCategories.length + 1));
    });
  });
}
