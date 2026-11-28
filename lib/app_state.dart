import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class AppState extends ChangeNotifier {
  ThemeMode themeMode = ThemeMode.system;
  Locale locale = const Locale('en');
  late File _file;

  Future<void> load() async {
    final dir = await getApplicationSupportDirectory();
    await dir.create(recursive: true);
    _file = File(p.join(dir.path, 'settings.json')); // kept outside the DB so restore never changes it
    try {
      final m = jsonDecode(await _file.readAsString()) as Map<String, dynamic>;
      themeMode = ThemeMode.values.byName(m['theme'] as String);
      locale = Locale(m['lang'] as String);
    } catch (_) {}
  }

  Future<void> _save() => _file.writeAsString(jsonEncode({'theme': themeMode.name, 'lang': locale.languageCode}));

  void setTheme(ThemeMode m) {
    themeMode = m;
    notifyListeners();
    _save();
  }

  void setLocale(Locale l) {
    locale = l;
    notifyListeners();
    _save();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);
  static AppState of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
