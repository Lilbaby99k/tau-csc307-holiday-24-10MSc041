import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

enum Field {
  fullName('Full name', 'Adewumi David Oluwadarasimi'),
  matric('Matric number', '24/10MSc041'),
  department('Department', 'Computer Science'),
  level('Level', '300 Level'),
  bio(
    'Short bio',
    'I enjoy building websites and learning how software works.',
  ),
  email('Email', ''),
  phone('Phone', ''),
  github('GitHub', '');

  const Field(this.label, this.initial);
  final String label;
  final String initial;
  bool get contact => initial.isEmpty;

  String normalize(String raw) {
    final value = raw.trim();
    return this == github && value.startsWith('@') && value.length > 1
        ? value.substring(1)
        : value;
  }

  String? error(String raw) {
    final v = normalize(raw);
    if (v.isEmpty) return contact ? null : 'Enter your ${label.toLowerCase()}.';
    if (this == email &&
        !RegExp(r'^[^\s@?&#]+@[^\s@?&#]+\.[^\s@?&#]+$').hasMatch(v))
      return 'Enter a valid email address.';
    if (this == phone &&
        (!RegExp(r'^\+?[0-9 ()-]+$').hasMatch(v) ||
            !RegExp(r'^\d{7,15}$').hasMatch(v.replaceAll(RegExp(r'\D'), ''))))
      return 'Use 7 to 15 digits, with an optional +.';
    if (this == github &&
        (!RegExp(r'^[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,37}[a-zA-Z0-9])?$')
                .hasMatch(v) ||
            v.contains('--')))
      return 'Enter a GitHub username, without a URL.';
    return null;
  }

  Uri? destination(String v) {
    if (v.isEmpty || error(v) != null) return null;
    return switch (this) {
      Field.email => Uri(scheme: 'mailto', path: v),
      Field.phone => Uri(
        scheme: 'tel',
        path: v.replaceAll(RegExp(r'[^0-9+]'), ''),
      ),
      Field.github => Uri.https('github.com', '/$v'),
      _ => null,
    };
  }
}

typedef Profile = Map<Field, String>;

abstract interface class ProfileStore {
  Future<Profile> read();
  Future<void> write(Profile values);
}

class LocalStore implements ProfileStore {
  final _prefs = SharedPreferencesAsync();
  static const _key = 'student.profile.v1';
  @override
  Future<Profile> read() async {
    final data = jsonDecode(
      await _prefs.getString(_key) ?? '{}',
    ) as Map<String, dynamic>;
    return {
      for (final f in Field.values) f: data[f.name] as String? ?? f.initial,
    };
  }

  @override
  Future<void> write(Profile values) => _prefs.setString(
    _key,
    jsonEncode({for (final e in values.entries) e.key.name: e.value}),
  );
}
