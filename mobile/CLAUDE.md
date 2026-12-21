# Mobile

Flutter Android app, offline-first. Dart package `habit_tracker`, application id `com.harrsh.habittracker`.

## Always enforced

- Use the `karpathy-guidelines` skill for every code change.
- Lints: `analysis_options.yaml` (flutter_lints plus stricter rules). Format: `dart format`. Never hand-format.
- After a change, run `dart format .`, `flutter analyze` and `flutter test` in `mobile`. Report failures as they are.
- No `package.json` here. The API lives in `../api`.
