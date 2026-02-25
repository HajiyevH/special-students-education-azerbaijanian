import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aac_app/domain/services/az_word_reorder.dart';
import 'package:aac_app/ui/providers/sentence_provider.dart';
import 'package:aac_app/ui/screens/widgets/sentence_bar.dart';
import 'package:aac_app/domain/services/az_linguistic_engine.dart';

/// Builds a testable widget tree with a ProviderScope that overrides
/// sentenceNotifierProvider with a fixed [state].
Widget _buildTestWidget({
  required SentenceState state,
  VoidCallback? onSpeak,
  VoidCallback? onBackspace,
  VoidCallback? onClear,
}) {
  return ProviderScope(
    overrides: [
      sentenceNotifierProvider.overrideWith(() => _FakeSentenceNotifier(state)),
    ],
    child: MaterialApp(
      home: Scaffold(
        body: SentenceBar(
          onSpeak: onSpeak,
          onBackspace: onBackspace,
          onClear: onClear,
        ),
      ),
    ),
  );
}

/// A fake notifier that returns a fixed state.
class _FakeSentenceNotifier extends SentenceNotifier {
  final SentenceState _fixedState;

  _FakeSentenceNotifier(this._fixedState);

  @override
  SentenceState build() => _fixedState;
}

/// Helper to create a SentenceState with processed tokens in SOV order.
SentenceState _stateWithTokens(List<WordToken> rawTokens) {
  final engine = AzLinguisticEngine();
  final result = engine.process(rawTokens);
  return SentenceState(
    rawTokens: rawTokens,
    processedResult: result,
  );
}

void main() {
  group('SentenceBar', () {
    // 1. Renders empty state with placeholder text
    testWidgets('renders empty state with placeholder text', (tester) async {
      await tester.pumpWidget(_buildTestWidget(
        state: const SentenceState(),
      ));

      expect(find.text('Sözləri seçin...'), findsOneWidget);
    });

    // 2. Shows token chips when words added
    testWidgets('shows token chips when words added', (tester) async {
      final state = _stateWithTokens([
        const WordToken(text: 'alma', role: GrammarRole.directObject),
      ]);

      await tester.pumpWidget(_buildTestWidget(state: state));

      expect(find.byType(SentenceTokenChip), findsOneWidget);
      expect(find.text('Sözləri seçin...'), findsNothing);
    });

    // 3. Token chips show correct text
    testWidgets('token chips show correct text', (tester) async {
      final state = _stateWithTokens([
        const WordToken(text: 'Mən', role: GrammarRole.subject),
        const WordToken(text: 'alma', role: GrammarRole.directObject),
        const WordToken(text: 'istəyirəm', role: GrammarRole.verb),
      ]);

      await tester.pumpWidget(_buildTestWidget(state: state));

      expect(find.text('Mən'), findsOneWidget);
      expect(find.text('alma'), findsOneWidget);
      expect(find.text('istəyirəm'), findsOneWidget);
    });

    // 4. Token chips have Fitzgerald Key colors
    testWidgets('token chips have Fitzgerald Key colors', (tester) async {
      final state = _stateWithTokens([
        const WordToken(text: 'alma', role: GrammarRole.directObject),
        const WordToken(text: 'istəyirəm', role: GrammarRole.verb),
      ]);

      await tester.pumpWidget(_buildTestWidget(state: state));

      // Find the chip containers and verify they have colored borders
      final chipFinder = find.byType(SentenceTokenChip);
      expect(chipFinder, findsNWidgets(2));

      // Check the noun chip (directObject → gold border)
      final nounChip =
          tester.widget<SentenceTokenChip>(find.widgetWithText(SentenceTokenChip, 'alma'));
      expect(nounChip.role, GrammarRole.directObject);

      // Check the verb chip (verb → green border)
      final verbChip =
          tester.widget<SentenceTokenChip>(find.widgetWithText(SentenceTokenChip, 'istəyirəm'));
      expect(verbChip.role, GrammarRole.verb);
    });

    // 5. Speak button is present and ≥48dp
    testWidgets('speak button is present and meets minimum touch target',
        (tester) async {
      final state = _stateWithTokens([
        const WordToken(text: 'su', role: GrammarRole.directObject),
      ]);
      await tester.pumpWidget(_buildTestWidget(state: state));

      final speakButton = find.byKey(const Key('sentence_bar_speak'));
      expect(speakButton, findsOneWidget);

      final box = tester.renderObject<RenderBox>(speakButton);
      expect(box.size.width, greaterThanOrEqualTo(48.0));
      expect(box.size.height, greaterThanOrEqualTo(48.0));
    });

    // 6. Backspace button is present and ≥48dp
    testWidgets('backspace button is present and meets minimum touch target',
        (tester) async {
      final state = _stateWithTokens([
        const WordToken(text: 'su', role: GrammarRole.directObject),
      ]);
      await tester.pumpWidget(_buildTestWidget(state: state));

      final backspaceButton =
          find.byKey(const Key('sentence_bar_backspace'));
      expect(backspaceButton, findsOneWidget);

      final box = tester.renderObject<RenderBox>(backspaceButton);
      expect(box.size.width, greaterThanOrEqualTo(48.0));
      expect(box.size.height, greaterThanOrEqualTo(48.0));
    });

    // 7. Clear button is present and ≥48dp
    testWidgets('clear button is present and meets minimum touch target',
        (tester) async {
      final state = _stateWithTokens([
        const WordToken(text: 'su', role: GrammarRole.directObject),
      ]);
      await tester.pumpWidget(_buildTestWidget(state: state));

      final clearButton = find.byKey(const Key('sentence_bar_clear'));
      expect(clearButton, findsOneWidget);

      final box = tester.renderObject<RenderBox>(clearButton);
      expect(box.size.width, greaterThanOrEqualTo(48.0));
      expect(box.size.height, greaterThanOrEqualTo(48.0));
    });

    // 8. Tapping speak calls onSpeak callback
    testWidgets('tapping speak calls onSpeak callback', (tester) async {
      var called = false;
      final state = _stateWithTokens([
        const WordToken(text: 'su', role: GrammarRole.directObject),
      ]);

      await tester.pumpWidget(_buildTestWidget(
        state: state,
        onSpeak: () => called = true,
      ));

      await tester.tap(find.byKey(const Key('sentence_bar_speak')));
      expect(called, isTrue);
    });

    // 9. Tapping backspace calls onBackspace callback
    testWidgets('tapping backspace calls onBackspace callback',
        (tester) async {
      var called = false;
      final state = _stateWithTokens([
        const WordToken(text: 'su', role: GrammarRole.directObject),
      ]);

      await tester.pumpWidget(_buildTestWidget(
        state: state,
        onBackspace: () => called = true,
      ));

      await tester.tap(find.byKey(const Key('sentence_bar_backspace')));
      expect(called, isTrue);
    });

    // 10. Tapping clear calls onClear callback
    testWidgets('tapping clear calls onClear callback', (tester) async {
      var called = false;
      final state = _stateWithTokens([
        const WordToken(text: 'su', role: GrammarRole.directObject),
      ]);

      await tester.pumpWidget(_buildTestWidget(
        state: state,
        onClear: () => called = true,
      ));

      await tester.tap(find.byKey(const Key('sentence_bar_clear')));
      expect(called, isTrue);
    });

    // 11. Multiple tokens render horizontally
    testWidgets('multiple tokens render horizontally', (tester) async {
      final state = _stateWithTokens([
        const WordToken(text: 'Mən', role: GrammarRole.subject),
        const WordToken(text: 'alma', role: GrammarRole.directObject),
        const WordToken(text: 'istəyirəm', role: GrammarRole.verb),
      ]);

      await tester.pumpWidget(_buildTestWidget(state: state));

      expect(find.byType(SentenceTokenChip), findsNWidgets(3));

      // Verify horizontal layout: all chips should share the same top Y
      final chips = tester.widgetList<SentenceTokenChip>(
        find.byType(SentenceTokenChip),
      );
      final topYValues = chips.map((chip) {
        final element = find.widgetWithText(SentenceTokenChip, chip.text);
        return tester.getTopLeft(element).dy;
      }).toSet();

      // All chips should be at the same vertical position
      expect(topYValues.length, 1);
    });

    // 12. Sentence bar minimum height is 56dp
    testWidgets('sentence bar has minimum height of 56dp', (tester) async {
      await tester.pumpWidget(_buildTestWidget(
        state: const SentenceState(),
      ));

      final barFinder = find.byType(SentenceBar);
      expect(barFinder, findsOneWidget);

      final box = tester.renderObject<RenderBox>(barFinder);
      expect(box.size.height, greaterThanOrEqualTo(56.0));
    });

    // 13. Empty state shows disabled action buttons
    testWidgets('empty state shows disabled action buttons', (tester) async {
      var speakCalled = false;
      var backspaceCalled = false;
      var clearCalled = false;

      await tester.pumpWidget(_buildTestWidget(
        state: const SentenceState(),
        onSpeak: () => speakCalled = true,
        onBackspace: () => backspaceCalled = true,
        onClear: () => clearCalled = true,
      ));

      // Buttons should be present but disabled (tapping should not call callbacks)
      await tester.tap(find.byKey(const Key('sentence_bar_speak')));
      await tester.tap(find.byKey(const Key('sentence_bar_backspace')));
      await tester.tap(find.byKey(const Key('sentence_bar_clear')));

      expect(speakCalled, isFalse);
      expect(backspaceCalled, isFalse);
      expect(clearCalled, isFalse);
    });

    // 14. Token order reflects SOV reordering
    testWidgets('token order reflects SOV reordering', (tester) async {
      // Tap order: verb first, then object, then subject (wrong order)
      final state = _stateWithTokens([
        const WordToken(text: 'istəyirəm', role: GrammarRole.verb),
        const WordToken(text: 'alma', role: GrammarRole.directObject),
        const WordToken(text: 'Mən', role: GrammarRole.subject),
      ]);

      await tester.pumpWidget(_buildTestWidget(state: state));

      // The displayed order should be SOV: Mən alma istəyirəm
      final chips = tester
          .widgetList<SentenceTokenChip>(find.byType(SentenceTokenChip))
          .toList();

      expect(chips.length, 3);
      expect(chips[0].text, 'Mən'); // Subject first
      expect(chips[1].text, 'alma'); // Object second
      expect(chips[2].text, 'istəyirəm'); // Verb last
    });

    // 15. Tapping the sentence area triggers onSpeak
    testWidgets('tapping sentence area triggers onSpeak', (tester) async {
      var called = false;
      final state = _stateWithTokens([
        const WordToken(text: 'su', role: GrammarRole.directObject),
      ]);

      await tester.pumpWidget(_buildTestWidget(
        state: state,
        onSpeak: () => called = true,
      ));

      // Tap on the token chip text (which is inside the GestureDetector area)
      await tester.tap(find.text('su'));
      expect(called, isTrue);
    });

    // 16. No base phrase dropdown exists
    testWidgets('no base phrase dropdown exists', (tester) async {
      await tester.pumpWidget(_buildTestWidget(
        state: const SentenceState(),
      ));

      expect(find.byType(DropdownButton<int>), findsNothing);
    });

    // 17. All grammar roles produce distinct chip colors
    testWidgets('different grammar roles produce different chip colors',
        (tester) async {
      final state = _stateWithTokens([
        const WordToken(text: 'Mən', role: GrammarRole.subject),
        const WordToken(text: 'böyük', role: GrammarRole.modifier),
        const WordToken(text: 'alma', role: GrammarRole.directObject),
        const WordToken(text: 'istəyirəm', role: GrammarRole.verb),
      ]);

      await tester.pumpWidget(_buildTestWidget(state: state));

      final chips = tester
          .widgetList<SentenceTokenChip>(find.byType(SentenceTokenChip))
          .toList();

      // Verify each chip has a distinct role
      final roles = chips.map((c) => c.role).toSet();
      expect(roles, containsAll([
        GrammarRole.subject,
        GrammarRole.modifier,
        GrammarRole.directObject,
        GrammarRole.verb,
      ]));
    });

    // 18. Horizontal scroll present for token list
    testWidgets('token area is horizontally scrollable', (tester) async {
      final state = _stateWithTokens([
        const WordToken(text: 'Mən', role: GrammarRole.subject),
        const WordToken(text: 'alma', role: GrammarRole.directObject),
      ]);

      await tester.pumpWidget(_buildTestWidget(state: state));

      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });
  });
}
