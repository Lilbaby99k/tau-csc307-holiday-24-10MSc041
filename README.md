# TAU CSC307 holiday assignment

## App 1 · Student Digital ID & Profile Card

**Adewumi David Oluwadarasimi**<br>
**24/10MSc041**<br>
Computer Science · 300 Level

One Flutter screen serves Android and iOS. The Dark mode switch controls the whole app. Email, phone and GitHub display “Not provided” until contact values are supplied.

## Source and verification status

No Flutter SDK was installed or run in the preparation workspace. The Android and iOS runner files were assembled from Flutter **3.50.3** stable app templates (revision 493b58a7f990) with the matching template images. This is the template reference only. The Flutter version used to build the app is pending the first local run.

The Dart files were formatted with a standalone formatter. Flutter analysis, widget tests, Android build, device checks and screenshots are pending. The iOS target has not been built or tested.

## Run on Android first

Use a Flutter installation with Android tooling compatible with the templates, a configured Android SDK and a connected Android phone with USB debugging enabled or a running emulator. From the repository root run the following commands.

```sh
cd app1_profile_card
flutter --version
flutter doctor -v
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run -d ANDROID_DEVICE_ID
```

Replace ANDROID_DEVICE_ID with the Android device ID listed by Flutter. Record the Flutter version reported by the first command when verifying the build.

The widget tests cover a 320 × 568 logical screen, normal and doubled text, theme changes, long contact values and wide-screen centering. On Android, check that the full name and contact rows remain readable while scrolling in both modes, then repeat with the device font size increased.

## Android screenshots

[Capture folder](app1_profile_card/screenshots/) · Pending the Android run. Save the light and dark device captures as `light.png` and `dark.png` in that folder and link them here after verification.

## iOS

On macOS with Xcode and an iOS simulator configured, use the same app directory and run `flutter run -d IOS_DEVICE_ID` with the simulator ID from `flutter devices`.
