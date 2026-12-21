import 'package:app1_profile_card/main.dart';
import 'package:app1_profile_card/profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class MemoryStore implements ProfileStore {
  Profile data = {};
  bool reject = false;
  @override
  Future<Profile> read() async => data;
  @override
  Future<void> write(Profile values) async {
    if (reject) throw StateError('Unavailable');
    data = Map.of(values);
  }
}

void main() {
  test('Validates contacts before creating external links', () {
    expect(Field.email.destination('bad'), isNull);
    expect(Field.email.destination('a@example.invalid')?.scheme, 'mailto');
    expect(
      Field.phone.destination('+234 800 000 0000')?.path,
      '+2348000000000',
    );
    expect(Field.github.destination('user/repo'), isNull);
    expect(Field.github.normalize(' @student '), 'student');
    expect(Field.github.destination('student')?.host, 'github.com');
    expect(Field.fullName.error('  '), isNotNull);
  });

  testWidgets('Save, reload, cancel and clear a contact', (tester) async {
    final store = MemoryStore();
    Future<void> tap(String label) async {
      final target = find.text(label);
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    Future<void> editEmail(String value, String action) async {
      await tester.ensureVisible(find.byTooltip('Edit Email'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Edit Email'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), value);
      await tap(action);
    }

    await tester.pumpWidget(ProfileApp(store: store));
    await tester.pumpAndSettle();
    await tap('Email');
    await tester.enterText(find.byType(TextFormField), 'invalid');
    await tap('Save');
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(store.data, isEmpty);
    await tester.enterText(find.byType(TextFormField), 'a@example.invalid');
    await tap('Save');
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(ProfileApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('a@example.invalid'), findsOneWidget);
    await editEmail('b@example.invalid', 'Cancel');
    expect(store.data[Field.email], 'a@example.invalid');
    await editEmail('', 'Save');
    expect(find.text('Not provided'), findsNWidgets(3));
  });

  testWidgets(
    'A failed save keeps the draft open and the original profile intact',
    (tester) async {
      final store = MemoryStore()..reject = true;
      await tester.pumpWidget(ProfileApp(store: store));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Computer Science'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Computing');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Could not save. Please try again.'), findsOneWidget);
      expect(find.text('Computing'), findsOneWidget);
      expect(store.data, isEmpty);
    },
  );
}
