# Lab L4 · 67115618

วสุธร อังศุภานิช · COE67-332 · PI 2-1

Flutter task app: Home owns the task list, Add returns Task?, Detail receives Task by constructor and returns bool?. See answers.md for story mapping, actual test results, lifecycle log and AI disclosure.

## Run

```sh
flutter create . --project-name lab04_navigation --platforms=android,web --empty
flutter pub get
flutter run
flutter test
```

Platform folders and generated files are intentionally excluded. Flutter 3.50.0 / Dart 3.14.0 was used for verification; the source follows the supplied Flutter lab starter. On a Windows machine whose Java locale uses the Buddhist calendar, run Android builds with JAVA_TOOL_OPTIONS set to `-Duser.language=en -Duser.country=US` for that terminal; this avoids the APK ZIP date-range error.

## Submission

Submit five separately renamed Dart source files, four PNGs and the answers Markdown, all prefixed 67115618_L4_, plus this repository URL. Do not upload the project folder or a ZIP to Classroom. The lib/ paths are the runnable sources; the renamed submission files keep those original imports and are intended for separate attachment, not compilation in a flat folder.

All seven starter widget tests passed, and screenshots in evidence/ were captured from the Android emulator. See answers.md before submission and revise the explanation to reflect your own understanding.
