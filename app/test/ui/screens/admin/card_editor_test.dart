import 'package:aac_app/domain/entities/card.dart';
import 'package:aac_app/domain/entities/grammar_variation.dart';
import 'package:aac_app/domain/entities/word_type.dart';
import 'package:aac_app/domain/repositories/card_repository.dart';
import 'package:aac_app/ui/providers/app_providers.dart';
import 'package:aac_app/ui/screens/admin/card_editor_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCardRepository extends Mock implements CardRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime(2026, 1, 1);
  final original = AacCard(
    id: 'core-verb',
    labelAz: 'İstəyirəm',
    audioUri: 'asset://audio/isteyirem.wav',
    imageUri: 'asset://symbols/food/apple.png',
    isHidden: true,
    sortOrder: 7,
    wordType: WordType.verb,
    isCore: true,
    priorityLevel: PriorityLevel.level2,
    grammarRole: GrammarRole.verb,
    rootForm: 'istəmək',
    createdAt: now,
    updatedAt: now,
  );

  setUpAll(() => registerFallbackValue(original));
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('com.llfbandit.record/messages'),
          (_) async => null,
        );
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('com.llfbandit.record/messages'),
          null,
        );
  });

  for (final removeMedia in [false, true]) {
    testWidgets(
      'editing preserves grammar metadata; remove media=$removeMedia',
      (tester) async {
        final repo = MockCardRepository();
        when(() => repo.update(any())).thenAnswer((_) async {});
        await tester.pumpWidget(
          ProviderScope(
            overrides: [cardRepositoryProvider.overrideWithValue(repo)],
            child: MaterialApp(
              home: Builder(
                builder: (context) {
                  return Scaffold(
                    body: TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => CardEditorScreen(
                            card: original,
                            categoryId: 'food',
                          ),
                        ),
                      ),
                      child: const Text('Open'),
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField).first, 'İstəyirəm!');
        tester.testTextInput.hide();
        await tester.pumpAndSettle();
        if (removeMedia) {
          await tester.ensureVisible(find.text('Şəkili Sil'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Şəkili Sil'));
          await tester.pump();
          await tester.ensureVisible(find.text('Səsi Sil'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Səsi Sil'));
          await tester.pump();
        }
        await tester.ensureVisible(find.text('Yadda saxla'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Yadda saxla'));
        await tester.pumpAndSettle();
        final saved =
            verify(() => repo.update(captureAny())).captured.single as AacCard;
        expect(saved.labelAz, 'İstəyirəm!');
        expect(saved.id, original.id);
        expect(saved.categoryId, isNull);
        expect(saved.grammarRole, GrammarRole.verb);
        expect(saved.wordType, WordType.verb);
        expect(saved.isCore, isTrue);
        expect(saved.priorityLevel, PriorityLevel.level2);
        expect(saved.rootForm, original.rootForm);
        expect(saved.isHidden, isTrue);
        expect(saved.sortOrder, 7);
        expect(saved.createdAt, now);
        expect(saved.imageUri, removeMedia ? null : original.imageUri);
        expect(saved.audioUri, removeMedia ? null : original.audioUri);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
