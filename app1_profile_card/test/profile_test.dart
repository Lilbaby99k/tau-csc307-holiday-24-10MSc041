import 'package:app1_profile_card/main.dart';
import 'package:app1_profile_card/theme/app_theme.dart';
import 'package:app1_profile_card/widgets/contact_row.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets('320px width at scale $scale preserves data in both modes', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(const ProfileApp());
      final toggle = find.byType(Switch);
      for (final brightness in [Brightness.light, Brightness.dark]) {
        final theme = Theme.of(tester.element(find.byType(Scaffold)));
        expect(theme.brightness, brightness);
        expect(
          tester.widget<Switch>(toggle).value,
          brightness == Brightness.dark,
        );
        for (final content in [
          'ADO',
          'Adewumi David Oluwadarasimi',
          'Matric no.  24/10MSc041',
          'Computer Science',
          '300 Level',
          'I enjoy building websites and learning how software works.',
          'Email',
          'Phone',
          'GitHub',
        ]) {
          expect(find.text(content), findsOneWidget);
        }
        expect(find.byType(ListTile), findsNWidgets(3));
        expect(find.text('Not provided'), findsNWidgets(3));
        await tester.ensureVisible(find.text('Not provided').last);
        await tester.pumpAndSettle();
        expect(find.text('GitHub').hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(toggle);
        await tester.pumpAndSettle();
        await tester.tap(toggle);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      expect(tester.widget<Switch>(toggle).value, isFalse);
    });
  }

  for (final theme in [AppTheme.light, AppTheme.dark]) {
    testWidgets('long contact wraps in ${theme.brightness}', (tester) async {
      const value = 'verylongunbrokencontactforlayouttesting@example.invalid';
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: const SingleChildScrollView(
                child: SizedBox(
                  width: 280,
                  child: ContactRow(
                    icon: Icons.mail_outline,
                    label: 'Email',
                    value: value,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.text(value)).height, greaterThan(60));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('wide layouts center the card and limit its width', (
    tester,
  ) async {
    await tester.pumpWidget(const ProfileApp());
    final card = tester.getRect(find.byType(Card).first);
    expect(card.width, lessThanOrEqualTo(560));
    expect(card.center.dx, tester.getCenter(find.byType(Scaffold)).dx);
  });
}
