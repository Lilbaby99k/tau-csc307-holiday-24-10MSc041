# TAU CSC307 Holiday Assignment

This repository contains four Flutter applications developed for the Thomas Adewumi University CSC307 holiday assignment.

## Student

**Adewumi David Oluwadarasimi**  
**Matric number:** 24/10MSc041  
**Department:** Computer Science  
**Level:** 300 Level

## Applications

| App | Project | Description | Current verification status |
|---|---|---|---|
| App 1 | Student Digital ID & Profile Card | Student profile card with light/dark theme support and contact details. | Dart files formatted. Flutter analysis, automated tests, Android build/device checks and screenshots were still pending in the existing project notes. iOS has not been built or tested. |
| App 2 | Unit Converter & GPA/CGPA Calculator | Unit conversion tools and GPA/CGPA calculation. | 16 automated tests reported passing; analysis and Android testing reported passing; two Android screenshots reported captured. |
| App 3 | Personal Expense & Budget Tracker | Personal expense recording and budgeting. | 22 automated tests reported passing; analysis and Android testing reported passing; two Android screenshots reported captured. Some final interaction checks were still pending. |
| App 4 | Notes & Tasks | Notes and task management with offline persistence. | Physical Android testing, offline restart verification and Android screenshots reported completed. GitHub upload of App 4 was still pending at the time this README was prepared. |

> Verification status reflects the latest recorded project updates available when this README was prepared. Re-run the checks locally before final submission and update this section if anything changes.

## Project structure

The repository is organized into separate application folders:

- `app1_profile_card/`
- `app2_unit_converter_gpa_calculator/`
- `app3_expense_tracker/`
- `app4_notes_app/`

Each app is maintained independently. Run Flutter commands from the relevant app folder.

## Requirements

- Flutter SDK
- Dart SDK included with Flutter
- Android Studio or Android SDK command-line tools
- Android emulator or a physical Android device with USB debugging enabled

For iOS builds, a Mac with Xcode and an iOS simulator or device is required.

## Running an application

From the repository root, enter the folder for the app you want to run. For example:

```sh
cd app4_notes_app
flutter --version
flutter doctor -v
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run
```

To run another application, replace `app4_notes_app` with its folder name. If a project does not contain automated tests, Flutter may report that no test files were found.

## App 1 · Student Digital ID & Profile Card

One Flutter screen serves Android and iOS. The Dark mode switch controls the whole app. Email, phone and GitHub display “Not provided” until contact values are supplied.

### App 1 source and verification notes

The existing App 1 notes state that the Android and iOS runner files were assembled from Flutter **3.50.3** stable app templates (revision 493b58a7f990). This is a template reference, not confirmation of the Flutter version used for a successful build. The original notes report that the Dart files were formatted with a standalone formatter, while Flutter analysis, widget tests, Android build/device checks and screenshots were pending. The iOS target had not been built or tested.

### App 1 Android checks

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

The existing widget-test notes describe coverage for a 320 × 568 logical screen, normal and doubled text, theme changes, long contact values and wide-screen centering. Confirm these checks against the current test files before relying on them for final grading.

## Final submission checklist

- [ ] Confirm all four app folders are present on the `main` branch.
- [ ] Run `flutter pub get`, `flutter analyze` and `flutter test` separately in each app folder.
- [ ] Build and launch each app on Android.
- [ ] Confirm screenshots are present in the repository and correspond to the final app versions.
- [ ] Review this README and update any verification status that has changed.
- [ ] Confirm the repository contains the final versions required for submission.

## Notes

Apps 1–4 are separate coursework projects. Changes to this shared README do not modify their application source code.
