import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../app_state.dart';
import '../db.dart';
import '../export.dart';
import '../l10n.dart';

class SettingsPage extends StatelessWidget {
  final VoidCallback onRestored;
  const SettingsPage({super.key, required this.onRestored});

  void _msg(BuildContext c, String m) =>
      ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

  String _stamp() {
    final n = DateTime.now();
    String t(int v) => v.toString().padLeft(2, '0');
    return '${n.year}${t(n.month)}${t(n.day)}-${t(n.hour)}${t(n.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    final db = AppDb.instance;

    Future<void> run(Future<void> Function() f) async {
      try {
        await f();
      } catch (e) {
        if (context.mounted) _msg(context, '${s.t('error')}: $e');
      }
    }

    Future<void> export(String ext, Future<List<int>> Function() bytes) => run(() async {
          final path = await FilePicker.platform.saveFile(
            fileName: 'customers-${_stamp()}.$ext',
            type: FileType.custom,
            allowedExtensions: [ext],
          );
          if (path == null) return;
          await File(path).writeAsBytes(await bytes());
          if (context.mounted) _msg(context, '${s.t('exported')}: $path');
        });

    return ListView(padding: const EdgeInsets.all(24), children: [
      Text(s.t('settings'), style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.t('theme'), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<ThemeMode>(
              selected: {app.themeMode},
              onSelectionChanged: (v) => app.setTheme(v.first),
              segments: [
                ButtonSegment(value: ThemeMode.light, label: Text(s.t('light')), icon: const Icon(Icons.light_mode)),
                ButtonSegment(value: ThemeMode.dark, label: Text(s.t('dark')), icon: const Icon(Icons.dark_mode)),
                ButtonSegment(value: ThemeMode.system, label: Text(s.t('system')), icon: const Icon(Icons.computer)),
              ],
            ),
            const SizedBox(height: 20),
            Text(s.t('language'), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              selected: {app.locale.languageCode},
              onSelectionChanged: (v) => app.setLocale(Locale(v.first)),
              segments: const [
                ButtonSegment(value: 'en', label: Text('English')),
                ButtonSegment(value: 'ar', label: Text('العربية')),
              ],
            ),
          ]),
        ),
      ),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.t('exportData'), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(spacing: 12, runSpacing: 8, children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.picture_as_pdf),
                label: Text(s.t('exportPdf')),
                onPressed: () => export('pdf', () async => customersToPdf(await db.all(),
                    rtl: s.ar, title: s.t('customers'), headers: [s.t('name'), s.t('phone'), s.t('email'), s.t('city'), s.t('balance')])),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.table_chart),
                label: Text(s.t('exportCsv')),
                onPressed: () => export('csv', () async => utf8.encode(customersToCsv(await db.all()))),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.data_object),
                label: Text(s.t('exportJson')),
                onPressed: () => export('json', () async => utf8.encode(customersToJson(await db.all()))),
              ),
            ]),
          ]),
        ),
      ),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${s.t('backup')} / ${s.t('restore')}', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SelectableText('${s.t('dbPath')}: ${db.path}', textDirection: TextDirection.ltr),
            const SizedBox(height: 12),
            Wrap(spacing: 12, runSpacing: 8, children: [
              FilledButton.icon(
                icon: const Icon(Icons.save_alt),
                label: Text(s.t('backup')),
                onPressed: () => run(() async {
                  final path = await FilePicker.platform.saveFile(
                    fileName: 'business-desk-${_stamp()}.db',
                    type: FileType.custom,
                    allowedExtensions: ['db'],
                  );
                  if (path == null) return;
                  await db.backupTo(path);
                  if (context.mounted) _msg(context, '${s.t('backupDone')}: $path');
                }),
              ),
              FilledButton.tonalIcon(
                icon: const Icon(Icons.restore),
                label: Text(s.t('restore')),
                onPressed: () => run(() async {
                  final r = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['db', 'sqlite']);
                  final path = r?.files.single.path;
                  if (path == null) return;
                  final ok = await db.restoreFrom(path);
                  if (!context.mounted) return;
                  _msg(context, ok ? s.t('restoreDone') : s.t('restoreBad'));
                  if (ok) onRestored();
                }),
              ),
            ]),
          ]),
        ),
      ),
    ]);
  }
}
