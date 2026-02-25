import 'package:aac_app/data/database/app_database.dart';
import 'package:aac_app/domain/entities/card.dart';
import 'package:aac_app/domain/entities/category.dart' as domain;
import 'package:aac_app/domain/entities/grammar_variation.dart';
import 'package:aac_app/domain/entities/word_type.dart';
import 'package:aac_app/ui/providers/app_providers.dart';
import 'package:aac_app/ui/screens/admin/storage_cabinet_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;

  final now = DateTime(2024, 1, 1);

  AacCard createCard({
    required String id,
    required String labelAz,
    PriorityLevel priorityLevel = PriorityLevel.level1,
    GrammarRole grammarRole = GrammarRole.directObject,
    WordType wordType = WordType.noun,
    int sortOrder = 0,
  }) {
    return AacCard(
      id: id,
      categoryId: 'cat-1',
      labelAz: labelAz,
      isHidden: false,
      sortOrder: sortOrder,
      wordType: wordType,
      priorityLevel: priorityLevel,
      grammarRole: grammarRole,
      createdAt: now,
      updatedAt: now,
    );
  }

  Future<void> seedCards(AppDatabase db, List<AacCard> cards) async {
    await db.categoryDao.insertCategory(domain.Category(
      id: 'cat-1',
      nameAz: 'Test',
      sortOrder: 0,
      isHidden: false,
      createdAt: now,
      updatedAt: now,
    ));
    await db.cardDao.insertAll(cards);
  }

  Widget buildScreen(AppDatabase db) {
    return ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const MaterialApp(
        home: StorageCabinetScreen(),
      ),
    );
  }

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  group('StorageCabinetScreen', () {
    testWidgets('renders with search bar and AppBar title', (tester) async {
      await seedCards(database, []);
      await tester.pumpWidget(buildScreen(database));
      await tester.pumpAndSettle();

      expect(find.text('Söz anbarı'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
      expect(find.byIcon(Icons.filter_list), findsOneWidget);
    });

    testWidgets('lists all words initially', (tester) async {
      await seedCards(database, [
        createCard(id: 'c1', labelAz: 'Alma', sortOrder: 0),
        createCard(id: 'c2', labelAz: 'Su', sortOrder: 1),
        createCard(
          id: 'c3',
          labelAz: 'Çörək',
          sortOrder: 2,
          priorityLevel: PriorityLevel.storage,
        ),
      ]);

      await tester.pumpWidget(buildScreen(database));
      await tester.pumpAndSettle();

      expect(find.text('Alma'), findsOneWidget);
      expect(find.text('Su'), findsOneWidget);
      expect(find.text('Çörək'), findsOneWidget);
    });

    testWidgets('word items show correct label', (tester) async {
      await seedCards(database, [
        createCard(id: 'c1', labelAz: 'Məktəb', sortOrder: 0),
      ]);

      await tester.pumpWidget(buildScreen(database));
      await tester.pumpAndSettle();

      expect(find.text('Məktəb'), findsOneWidget);
    });

    testWidgets('word items show priority badge', (tester) async {
      await seedCards(database, [
        createCard(
          id: 'c1',
          labelAz: 'Alma',
          priorityLevel: PriorityLevel.level1,
          sortOrder: 0,
        ),
        createCard(
          id: 'c2',
          labelAz: 'Su',
          priorityLevel: PriorityLevel.level2,
          sortOrder: 1,
        ),
        createCard(
          id: 'c3',
          labelAz: 'Çörək',
          priorityLevel: PriorityLevel.storage,
          sortOrder: 2,
        ),
      ]);

      await tester.pumpWidget(buildScreen(database));
      await tester.pumpAndSettle();

      // Each dropdown shows its current level label
      expect(find.text('L1'), findsOneWidget);
      expect(find.text('L2'), findsOneWidget);
      expect(find.text('Anbar'), findsOneWidget);
    });

    testWidgets('search filters words', (tester) async {
      await seedCards(database, [
        createCard(id: 'c1', labelAz: 'Alma', sortOrder: 0),
        createCard(id: 'c2', labelAz: 'Su', sortOrder: 1),
        createCard(id: 'c3', labelAz: 'Ayran', sortOrder: 2),
      ]);

      await tester.pumpWidget(buildScreen(database));
      await tester.pumpAndSettle();

      // All three visible
      expect(find.text('Alma'), findsOneWidget);
      expect(find.text('Su'), findsOneWidget);
      expect(find.text('Ayran'), findsOneWidget);

      // Type search query
      await tester.enterText(find.byType(TextField), 'Al');
      await tester.pumpAndSettle();

      expect(find.text('Alma'), findsOneWidget);
      expect(find.text('Su'), findsNothing);
      expect(find.text('Ayran'), findsNothing);
    });

    testWidgets('filter by priority level works', (tester) async {
      await seedCards(database, [
        createCard(
          id: 'c1',
          labelAz: 'Alma',
          priorityLevel: PriorityLevel.level1,
          sortOrder: 0,
        ),
        createCard(
          id: 'c2',
          labelAz: 'Su',
          priorityLevel: PriorityLevel.level2,
          sortOrder: 1,
        ),
        createCard(
          id: 'c3',
          labelAz: 'Çörək',
          priorityLevel: PriorityLevel.storage,
          sortOrder: 2,
        ),
      ]);

      await tester.pumpWidget(buildScreen(database));
      await tester.pumpAndSettle();

      // All visible initially
      expect(find.text('Alma'), findsOneWidget);
      expect(find.text('Su'), findsOneWidget);
      expect(find.text('Çörək'), findsOneWidget);

      // Open filter popup and select L2
      await tester.tap(find.byIcon(Icons.filter_list));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Səviyyə 2'));
      await tester.pumpAndSettle();

      // Only L2 word visible
      expect(find.text('Alma'), findsNothing);
      expect(find.text('Su'), findsOneWidget);
      expect(find.text('Çörək'), findsNothing);
    });

    testWidgets('priority change updates the word', (tester) async {
      await seedCards(database, [
        createCard(
          id: 'c1',
          labelAz: 'Alma',
          priorityLevel: PriorityLevel.level1,
          sortOrder: 0,
        ),
      ]);

      await tester.pumpWidget(buildScreen(database));
      await tester.pumpAndSettle();

      // Verify initial L1
      expect(find.text('L1'), findsOneWidget);

      // Tap the dropdown to open it
      await tester.tap(find.text('L1'));
      await tester.pumpAndSettle();

      // Select L2 from dropdown items
      // The dropdown menu shows L1, L2, Anbar - tap L2
      await tester.tap(find.text('L2').last);
      await tester.pumpAndSettle();

      // Verify the card now shows L2
      expect(find.text('L2'), findsOneWidget);
      expect(find.text('L1'), findsNothing);

      // Verify snackbar shown
      expect(find.text('Alma yeniləndi'), findsOneWidget);
    });

    testWidgets('shows grammar role badge', (tester) async {
      await seedCards(database, [
        createCard(
          id: 'c1',
          labelAz: 'Alma',
          grammarRole: GrammarRole.directObject,
          sortOrder: 0,
        ),
      ]);

      await tester.pumpWidget(buildScreen(database));
      await tester.pumpAndSettle();

      expect(find.text('Tamamlıq'), findsOneWidget);
    });

    testWidgets('shows word type badge', (tester) async {
      await seedCards(database, [
        createCard(
          id: 'c1',
          labelAz: 'Getmək',
          wordType: WordType.verb,
          sortOrder: 0,
        ),
      ]);

      await tester.pumpWidget(buildScreen(database));
      await tester.pumpAndSettle();

      expect(find.text('Feil'), findsOneWidget);
    });

    testWidgets('shows empty state when no words exist', (tester) async {
      await seedCards(database, []);
      await tester.pumpWidget(buildScreen(database));
      await tester.pumpAndSettle();

      expect(find.text('Söz yoxdur'), findsOneWidget);
    });
  });
}
