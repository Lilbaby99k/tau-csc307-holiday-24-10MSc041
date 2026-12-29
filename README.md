# TAU CSC307 Holiday Assignment

Four Flutter applications developed for the Thomas Adewumi University CSC307 holiday assignment.

## Student

**Adewumi David Oluwadarasimi**  
**Matric number:** 24/10MSc041  
**Department:** Computer Science  
**Level:** 300 Level

## Applications and progress

| App | Project | Description | Progress |
|---|---|---|---|
| App 1 | Student Digital ID & Profile Card | Student identity/profile screen with light and dark themes and editable contact details. | Source is in the repository. The existing project notes report formatting completed; Flutter analysis, automated tests, Android build/device checks and screenshots still require confirmation. iOS has not been tested. |
| App 2 | Unit Converter & GPA/CGPA Calculator | Unit conversion and weighted GPA/CGPA calculations. | Source is in the repository. 16 automated tests, analysis and Android testing were reported as passing. Two Android screenshots were reported captured/uploaded. |
| App 3 | Personal Expense & Budget Tracker | Record income and expenses, view balances and filter transactions. | Source is in the repository. 22 automated tests, analysis and Android testing were reported as passing. Two Android screenshots were captured; final interaction checks were still outstanding in the latest notes. |
| App 4 | Notes & Tasks | Create and manage notes and tasks with offline persistence. | Android device testing, offline restart verification and screenshots are reported complete. **Source code has not yet been pushed to this repository.** App 4 will be added after its source is available for upload. |

Progress statements reflect the latest recorded project updates and should be reconfirmed before final submission.

## Repository structure

```
app1_profile_card/
app2_unit_converter/
app3_expense_tracker/
README.md
```

**App 4 is intentionally not listed as an existing repository folder yet.** Its local project is being kept separate until it can be uploaded.

## Requirements

- Flutter SDK and its bundled Dart SDK
- Android Studio or Android SDK command-line tools
- Android emulator or physical Android device with USB debugging enabled
- For iOS builds: macOS, Xcode and an iOS simulator or device

## Run an application

From the repository root, enter the required app folder. For example:

```sh
cd app1_profile_card
flutter --version
flutter doctor -v
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run
```

To run App 2 or App 3, use `app2_unit_converter` or `app3_expense_tracker` as the folder name. Run each app's commands separately.

## Screenshots

Keep genuine Android device screenshots in each app's own `screenshots/` folder and link them here once the final image files are committed. Do not substitute design previews or emulator mockups for required device captures.

- **App 1:** Android screenshots still need to be confirmed and added.
- **App 2:** Two Android screenshots have been reported captured/uploaded; verify their repository paths before submission.
- **App 3:** Two Android screenshots have been captured; confirm they are committed at the documented paths.
- **App 4:** Screenshots are reported captured locally. Add them with the App 4 source upload later.

## Final submission checklist

- [ ] Confirm App 1 analysis, tests, Android build and device checks.
- [ ] Verify the App 2 and App 3 screenshot files and paths in GitHub.
- [ ] Complete App 3's remaining interaction checks.
- [ ] Upload App 4 source code and its genuine Android screenshots.
- [ ] Run `flutter pub get`, `flutter analyze` and `flutter test` in every app folder.
- [ ] Build and launch every app on Android.
- [ ] Review this README against the final repository contents.

Apps are maintained independently. Updating this shared README does not modify any app's source code.
