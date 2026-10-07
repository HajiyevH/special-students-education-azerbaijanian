# Local UI preview

For the stable preview, run from `app/`:

```sh
flutter build web --release --no-pub --no-web-resources-cdn
python3 -m http.server 8080 --bind 127.0.0.1 --directory build/web
```

Open http://127.0.0.1:8080. The Azerbaijani startup panel stays visible while Flutter initializes and offers a retry if loading fails. CanvasKit is served locally. Rebuild after code changes, then refresh the browser.

For development with hot reload, use `flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8080` instead.

This runs the actual Flutter screens and seeds the bundled vocabulary into a temporary in-memory SQL.js database. Refreshing the page resets edits. Native application data is untouched. Browser asset playback is available; custom file media, recording and backup/restore require native device validation and are not supported by this preview.

`audio-preview.js` unlocks a Web Audio context synchronously on pointer/keyboard gestures, before asynchronous Flutter file/form loading. The conditional browser AudioService fetches and caches decoded bundled clips, plays sentence words in order, and cancels the remaining sequence on a new tap/stop. Native audio and recording still use just_audio/record. Playback failures appear on the board instead of being silently logged. After changing the web entry point, fully refresh the browser tab.

Check the browser playback logic with `node --test test/web/audio_preview_test.mjs` from `app/`. Isolated Chrome testing also verified actual Mən/gedirəm taps and Səsləndir playback, plus the three-clip Mən evə gedirəm sequence. This checks playback completion and decoding; human pronunciation and other-browser/device checks remain separate.

The browser executor uses Drift's existing SQL.js integration, with SQL.js 1.13.0 vendored from its npm distribution. `SQLJS_LICENSE` contains its MIT license. This runtime is only included in the web preview, with no new Dart dependencies. For a production browser application, replace this preview backend with Drift's supported persistent WASM setup and implement browser file/media workflows.
