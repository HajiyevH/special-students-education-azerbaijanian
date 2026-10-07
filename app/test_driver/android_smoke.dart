import 'dart:io';
import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  for (var attempt = 0; ; attempt++) {
    try {
      await integrationDriver(
        onScreenshot: (name, bytes, [args]) async {
          final file = File('build/android-smoke/screenshots/$name.png');
          await file.parent.create(recursive: true);
          await file.writeAsBytes(bytes);
          return bytes.isNotEmpty;
        },
      );
      return;
    } catch (error) {
      // The initial VM isolate can be replaced while the driver resumes it.
      // Retry only this startup handshake error, never a failed assertion.
      if (attempt >= 2 ||
          !error.toString().contains('[Sentinel kind: Collected')) {
        rethrow;
      }
      stderr.writeln(
        'Retrying Android driver connection after isolate startup.',
      );
      await Future<void>.delayed(const Duration(seconds: 1));
    }
  }
}
