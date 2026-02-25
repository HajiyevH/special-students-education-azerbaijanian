// Basic Flutter widget test for AAC App

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:aac_app/app.dart';

void main() {
  testWidgets('App starts without crashing', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: AacApp()));
    await tester.pump();

    // Verify splash screen shows app name (Səsim is the display name)
    expect(find.text('Səsim'), findsOneWidget);
  });
}
