# Android phone build and testing

## Install on a phone

The APK is named Səsim. It supports Android 7.0 (API 24) and newer. Copy the APK to the phone, open it from Downloads, and allow that file app to install unknown apps if prompted. No ElevenLabs key or login is needed; the starter audio is bundled.

These are test builds signed with a development key. Separate CI runs can use different keys. If an earlier preview cannot be updated, export any vocabulary/recording changes before uninstalling it and installing the new APK.

The delivered local file is `dist/Sesim-Android.apk` (98.3 MB), built from commit `9e5097d`. Its SHA-256 is `8cc96b151f6914a1b995b30dc87514de86acbb8b0b7b691a2bd283b52cbdc8ee`. It includes all 2,080 starter audio clips and the 100 ms pause between sentence words. Subsequent changes concern the test harness only; the delivered APK remains unchanged.

## Native phone check

The manual [Android workflow](../.github/workflows/android-phone-test.yml) builds a release APK and a separate integration-test APK, then boots an Android 14 / API 34 Pixel 6 emulator at 1080×2400, density 440. It tests the actual native SQLite and audio plugins.

Run it with:

```sh
gh workflow run android-phone-test.yml --ref main
```

The test checks startup, all seven categories through the category menu, contextual gedirəm and evə labels, Mən evə gedirəm ordering, native sentence playback, noun/verb forms, undo, clear, and staff settings. It exports five screenshots and a log. Recording, backup/restore, and subjective pronunciation/sound quality require separate device review.

Native screenshots: [board](screenshots/android-01-board.png), [categories](screenshots/android-02-categories.png), [sentence](screenshots/android-03-sentence.png), [noun forms](screenshots/android-04-noun-forms.png), [verb forms](screenshots/android-05-verb-forms.png).

### Verified result — 7 October 2026

The native smoke test passed on Android 14 in [run 37679941572](https://github.com/HajiyevH/special-students-education-azerbaijanian/actions/runs/37679941572), testing commit `0106a88`. The screenshots above come from that successful run. Product code and bundled assets match the delivered APK; intervening commits only repair CI/test setup.

- [x] Native SQLite startup and starter vocabulary
- [x] All seven categories accessible
- [x] Contextual gedirəm/evə and Azerbaijani SOV sentence
- [x] Three-word native audio sequence completes without missing-asset/playback errors
- [x] Noun and verb form dialogs
- [x] Undo, clear, and management navigation

This is an emulator check, not a physical-phone listening or recording test. The test driver retries only an observed isolate-startup handshake error; failed assertions and other errors remain failures.

On a configured local Android SDK/emulator:

```sh
cd app
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter build apk --debug --target=integration_test/app_flow_test.dart --target-platform=android-x64
cd ..
bash tools/test_android_phone.sh
```

The helper targets emulator-5554 and uses the already-built test APK. The Flutter screenshot surface is converted once per test; the binding restores it during teardown.

## APK build

From `app/` with Java 17 and the Android SDK installed:

```sh
flutter build apk --release
```

Output: `app/build/app/outputs/flutter-apk/app-release.apk`.

Do not add `--no-pub` to Android release/test builds with this Flutter version: the [upstream plugin-registration issue](https://github.com/flutter/flutter/issues/169336) can leave the integration-test plugin registered in a release build, or omit it when switching back to debug. Normal builds refresh the plugin metadata for their mode.

The workflow uses Gradle caching, bounds the test duration, limits emulator/Gradle memory, and frees unused tools on the disposable runner. This avoids installing a large Android toolchain on the developer Mac.
