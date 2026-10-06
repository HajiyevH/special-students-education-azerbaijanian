# Local UI preview

Run `flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8080` from `app/` and open http://127.0.0.1:8080.

This runs the actual Flutter screens and seeds the bundled vocabulary into a temporary in-memory SQL.js database. Refreshing the page resets edits. Native application data is untouched. Browser asset playback is available; custom file media, recording and backup/restore require native device validation and are not supported by this preview.

The browser executor uses Drift's existing SQL.js integration, with SQL.js 1.13.0 vendored from its npm distribution. `SQLJS_LICENSE` contains its MIT license. This runtime is only included in the web preview, with no new Dart dependencies. For a production browser application, replace this preview backend with Drift's supported persistent WASM setup and implement browser file/media workflows.
