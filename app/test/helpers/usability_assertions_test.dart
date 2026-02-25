import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/usability_assertions.dart';

void main() {
  group('UsabilityAssertions', () {
    group('assertMinTouchTarget', () {
      testWidgets('passes for 48dp+ widget', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(width: 60, height: 60, child: Container()),
            ),
          ),
        );
        UsabilityAssertions.assertMinTouchTarget(
          tester,
          find.byType(SizedBox).first,
          minSize: 48.0,
        );
      });

      testWidgets('fails for small widget', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(width: 30, height: 30, child: Container()),
            ),
          ),
        );
        expect(
          () => UsabilityAssertions.assertMinTouchTarget(
            tester,
            find.byType(SizedBox).first,
            minSize: 48.0,
          ),
          throwsA(isA<TestFailure>()),
        );
      });
    });

    group('assertAccessibleContrast', () {
      test('passes for black on white (21:1)', () {
        UsabilityAssertions.assertAccessibleContrast(
          Colors.black,
          Colors.white,
          minRatio: 4.5,
        );
      });

      test('fails for light gray on white', () {
        expect(
          () => UsabilityAssertions.assertAccessibleContrast(
            const Color(0xFFCCCCCC),
            Colors.white,
            minRatio: 4.5,
          ),
          throwsA(isA<TestFailure>()),
        );
      });
    });

    group('assertSOVOrder', () {
      test('passes for [subject, directObject, verb]', () {
        UsabilityAssertions.assertSOVOrder([
          'subject',
          'directObject',
          'verb',
        ]);
      });

      test('fails for [verb, subject, directObject]', () {
        expect(
          () => UsabilityAssertions.assertSOVOrder([
            'verb',
            'subject',
            'directObject',
          ]),
          throwsA(isA<TestFailure>()),
        );
      });

      test('handles no verb case', () {
        // Should not throw - no verb means nothing to check
        UsabilityAssertions.assertSOVOrder([
          'subject',
          'directObject',
        ]);
      });

      test('handles empty list', () {
        // Should not throw
        UsabilityAssertions.assertSOVOrder([]);
      });
    });

    group('assertAnimationDuration', () {
      test('passes for 250ms', () {
        UsabilityAssertions.assertAnimationDuration(
          const Duration(milliseconds: 250),
        );
      });

      test('fails for 500ms', () {
        expect(
          () => UsabilityAssertions.assertAnimationDuration(
            const Duration(milliseconds: 500),
          ),
          throwsA(isA<TestFailure>()),
        );
      });
    });

    group('assertPredictableLayout', () {
      test('passes for same order', () {
        UsabilityAssertions.assertPredictableLayout(
          ['A', 'B', 'C'],
          ['A', 'B', 'C'],
        );
      });

      test('fails for different order', () {
        expect(
          () => UsabilityAssertions.assertPredictableLayout(
            ['B', 'A', 'C'],
            ['A', 'B', 'C'],
          ),
          throwsA(isA<TestFailure>()),
        );
      });
    });

    group('FitzgeraldKeyColors', () {
      test('forRole returns correct colors', () {
        expect(FitzgeraldKeyColors.forRole('directObject'),
            equals(FitzgeraldKeyColors.noun));
        expect(FitzgeraldKeyColors.forRole('verb'),
            equals(FitzgeraldKeyColors.verb));
        expect(FitzgeraldKeyColors.forRole('modifier'),
            equals(FitzgeraldKeyColors.modifier));
        expect(FitzgeraldKeyColors.forRole('subject'),
            equals(FitzgeraldKeyColors.subject));
        expect(FitzgeraldKeyColors.forRole('social'),
            equals(FitzgeraldKeyColors.social));
        expect(FitzgeraldKeyColors.forRole('question'),
            equals(FitzgeraldKeyColors.question));
        expect(FitzgeraldKeyColors.forRole('unknown'),
            equals(FitzgeraldKeyColors.connector));
      });
    });

    group('Contrast ratio calculation', () {
      test('is correct for known pairs', () {
        // Black on white should be 21:1
        UsabilityAssertions.assertAccessibleContrast(
          Colors.black,
          Colors.white,
          minRatio: 21.0,
        );

        // Same color should be 1:1 (fails 4.5 threshold)
        expect(
          () => UsabilityAssertions.assertAccessibleContrast(
            Colors.white,
            Colors.white,
            minRatio: 4.5,
          ),
          throwsA(isA<TestFailure>()),
        );
      });
    });
  });
}
