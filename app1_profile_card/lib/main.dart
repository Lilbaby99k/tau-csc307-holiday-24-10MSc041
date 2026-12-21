import 'package:material_ui/material_ui.dart';

import 'screens/profile_screen.dart';
import 'theme/app_theme.dart';

import 'profile.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(ProfileApp(store: LocalStore()));
}

class ProfileApp extends StatefulWidget {
  const ProfileApp({super.key, this.store});
  final ProfileStore? store;

  @override
  State<ProfileApp> createState() => _ProfileAppState();
}

class _ProfileAppState extends State<ProfileApp> {
  bool _dark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Student Digital ID',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
      home: ProfileScreen(
        store: widget.store,
        darkMode: _dark,
        onModeChanged: (enabled) => setState(() => _dark = enabled),
      ),
    );
  }
}
