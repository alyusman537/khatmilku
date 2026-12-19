# AGENTS.md

## Project
- Flutter app (`pubspec.yaml`: `khatmilku`, Dart SDK `^3.12.2`); no monorepo/workspace tooling.
- Entrypoint: `lib/main.dart` (async startup loads Quran data, then launches `MaterialApp`).
- Layout: `lib/models/` data models, `lib/services/` app logic, `lib/screens/` UI, `lib/database/` Drift schema, `assets/data/quran.json` bundled Quran source.
- No CI, Makefile, or repo-local agent rule files were found; `README.md` is the default Flutter template.

## Commands
- Install deps: `flutter pub get`
- Static analysis: `flutter analyze` (uses `analysis_options.yaml` -> `package:flutter_lints/flutter.yaml`)
- Tests: `flutter test` (single test: `flutter test test/widget_test.dart`)
- Drift/codegen (when touching DB/models with generated code): `dart run build_runner build --delete-conflicting-outputs`

## Repo-specific notes
- `lib/main.dart` preloads Quran JSON via `QuranLoader.loadQuran()` before `runApp`; keep startup asset/loading behavior intact when changing app boot.
- `QuranLoader` (`lib/services/quran_loader.dart`) parses `assets/data/quran.json` in an isolate using `rootBundle.loadString`; `assets/data/quran.json` is large and must remain declared in `pubspec.yaml`.
- Drift schema is scaffolded in `lib/database/app_database.dart` (`part 'app_database.g.dart'`), but the generated `.g.dart` file is not present in the repo; DB-related changes may require codegen and wiring fixes before they compile.
- Several screens/services/models are placeholders (some files are empty or return hardcoded values); verify actual usage before assuming feature completeness.
- `test/widget_test.dart` is the stock Flutter counter test and does not match current `MyApp(surahs: ...)` API; update tests alongside behavior changes instead of relying on it as-is.
