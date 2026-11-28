import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'db.dart';

String customersToJson(List<Customer> l) => const JsonEncoder.withIndent('  ').convert([
      for (final c in l) {...c.toMap()}
    ]);

String _esc(String s) => '"${s.replaceAll('"', '""')}"';

/// UTF-8 with BOM so Excel opens Arabic text correctly.
String customersToCsv(List<Customer> l) {
  final b = StringBuffer('\uFEFFid,name,phone,email,city,balance,active,created_at\r\n');
  for (final c in l) {
    b.write('${c.id},${_esc(c.name)},${_esc(c.phone)},${_esc(c.email)},${_esc(c.city)},${c.balance},${c.active ? 1 : 0},${c.createdAt.toIso8601String()}\r\n');
  }
  return b.toString();
}

Future<List<int>> customersToPdf(List<Customer> l, {required bool rtl, required String title, required List<String> headers}) async {
  final font = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoNaskhArabic-Regular.ttf'));
  final doc = pw.Document(theme: pw.ThemeData.withFont(base: font, bold: font));
  final rows = [
    for (final c in l) [c.name, c.phone, c.email, c.city, c.balance.toStringAsFixed(2)]
  ];
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    textDirection: rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
    build: (_) => [
      pw.Header(level: 0, child: pw.Text(title, style: const pw.TextStyle(fontSize: 20))),
      pw.TableHelper.fromTextArray(
        headers: headers,
        data: rows,
        cellStyle: const pw.TextStyle(fontSize: 9),
        headerStyle: const pw.TextStyle(fontSize: 10, color: PdfColors.white),
        headerDecoration: const pw.BoxDecoration(color: PdfColors.indigo),
        cellAlignment: rtl ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
      ),
    ],
  ));
  return doc.save();
}
