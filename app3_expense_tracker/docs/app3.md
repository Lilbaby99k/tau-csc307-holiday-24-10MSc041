# App 3 · Personal Expense & Budget Tracker

Adewumi David Oluwadarasimi · 24/10MSc041 · CSC307

The app starts with three zero balances and no transactions. Entries stay in memory during the session. Closing the process clears them. The Android and iOS runners use the same Dart files in `lib/`.

## Categories

Income offers Allowance, Salary, Gift and Other. Expense offers Food, Transport, Data and Other. Switching types keeps a valid choice such as Other and clears any incompatible selection. The Home category filter follows the selected type. All types shows the seven categories together.

## How to explain the code

| Concept | What happens in App 3 |
| --- | --- |
| `Navigator.push<Transaction>` and `Navigator.pop` | Home waits for the form route. Save passes a valid transaction back. The back arrow and system Back return no entry, so Home leaves the ledger alone. |
| `Transaction` | An immutable entry has an ID, title, amount in kobo, category, type and calendar date. Even identical purchases have different IDs. |
| `Form` and `showDatePicker` | The form rejects blank titles, invalid or non-positive amounts, fractional kobo and missing categories. Expense and today are selected initially. Cancelling the calendar leaves the selected date unchanged. |
| `Ledger` and `setState` | Home rebuilds after a change. The ledger sums all income and all expenses in integer kobo. Subtraction can give a negative balance. The visible list applies both filters together without affecting those sums. |
| `ListView.builder` | Home builds the header and each visible row on demand, newest dates first. The header can scroll away on a small phone. |
| `Dismissible` with `ValueKey(entry.id)` | A left swipe removes the identified item, even if filtering has changed its position. |
| `SnackBar` and `SnackBarAction` | Undo puts the original object back in date and ID order. The ledger rejects a second copy of an existing ID. |

In `lib/models/money.dart`, ₦12.35 becomes 1,235 kobo. Adding ₦0.10 and ₦0.20 adds 10 and 20 kobo exactly. Only display formatting adds the currency sign, thousands separators and two decimal places.

## Verification

Flutter 3.50.1 stable · Dart 3.14.0. Run these commands from `app3_expense_tracker/` with a configured Flutter SDK.

```sh
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run -d ANDROID_DEVICE_ID
```

Replace `ANDROID_DEVICE_ID` with the phone or emulator ID from `flutter devices`. For the first device run, select Android. Run the iOS target separately on a Mac with Xcode.

Flutter analysis found no issues and all 22 model and widget tests passed after the income category update. Layout tests simulated 320 × 568 and 390 × 844 logical pixels at normal and double text sizes, keyboard insets and a long title. The Android ARM64 Flutter asset bundle compiled. Device testing and screenshots remain separate checks.

Use the fictional entries below for the manual walkthrough. The same four entries are used by the tests. Production starts empty.

| Action | Total income | Total expenses | Balance |
| --- | ---: | ---: | ---: |
| Add Allowance as income in the Allowance category, ₦20,000 | ₦20,000 | ₦0 | ₦20,000 |
| Add Jollof rice as Food, ₦2,000 | ₦20,000 | ₦2,000 | ₦18,000 |
| Add MTN bundle as Data, ₦1,000 | ₦20,000 | ₦3,000 | ₦17,000 |
| Add Bus to Ilorin as Transport, ₦3,000 | ₦20,000 | ₦6,000 | ₦14,000 |
| Select Expense and Data | ₦20,000 | ₦6,000 | ₦14,000 |
| Swipe MTN bundle left | ₦20,000 | ₦5,000 | ₦15,000 |
| Tap Undo | ₦20,000 | ₦6,000 | ₦14,000 |

Reset both filters. Confirm four entries, including only one MTN bundle. Try a blank title, zero, a negative amount and a missing category. The form should remain open and explain what to correct. Check that the keyboard leaves Save reachable and that long content can scroll.

## Android capture checklist

1. Run the app on Android. Enter the four transactions above and capture Home after Undo with both filters reset.
2. Open Add transaction. Enter a test amount, title and category. Dismiss the keyboard to show the date, then capture the form. Use Back to discard the draft.
3. Save the actual PNG captures as `screenshots/home.png` and `screenshots/add-transaction.png`. Review the images for unrelated notifications before committing. If the phone saves another format, keep the real extension and adjust the links.
4. When all four apps are ready, add the following section to the shared root README after checking the paths. Keep the existing name and matric number in the shared heading.

```md
## App 3 · Personal Expense & Budget Tracker

Record income and spending in naira, view the remaining balance, filter by type and category, and swipe left to delete a transaction with Undo. Transactions last for the current session.

Developed and checked with Flutter 3.50.1 stable and Dart 3.14.0.

[Home](app3_expense_tracker/screenshots/home.png) · [Add transaction](app3_expense_tracker/screenshots/add-transaction.png)
```
