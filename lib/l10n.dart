import 'package:flutter/widgets.dart';

/// Tiny dependency-free localization (en / ar).
class S {
  final Locale locale;
  S(this.locale);
  bool get ar => locale.languageCode == 'ar';

  static S of(BuildContext c) => Localizations.of<S>(c, S)!;
  static const delegate = _SDelegate();

  static const _t = <String, List<String>>{
    // key: [en, ar]
    'appTitle': ['Business Desk', 'مكتب الأعمال'],
    'dashboard': ['Dashboard', 'لوحة التحكم'],
    'customers': ['Customers', 'العملاء'],
    'settings': ['Settings', 'الإعدادات'],
    'totalCustomers': ['Total customers', 'إجمالي العملاء'],
    'activeCustomers': ['Active', 'النشطون'],
    'newThisMonth': ['New this month', 'جدد هذا الشهر'],
    'totalBalance': ['Total balance', 'إجمالي الرصيد'],
    'chartTitle': ['New customers per month', 'العملاء الجدد شهرياً'],
    'search': ['Search name, phone, email, city…', 'بحث بالاسم أو الهاتف أو البريد…'],
    'add': ['Add customer', 'إضافة عميل'],
    'edit': ['Edit', 'تعديل'],
    'delete': ['Delete', 'حذف'],
    'cancel': ['Cancel', 'إلغاء'],
    'save': ['Save', 'حفظ'],
    'name': ['Name', 'الاسم'],
    'phone': ['Phone', 'الهاتف'],
    'email': ['Email', 'البريد'],
    'city': ['City', 'المدينة'],
    'balance': ['Balance', 'الرصيد'],
    'active': ['Active', 'نشط'],
    'created': ['Created', 'تاريخ الإنشاء'],
    'required': ['Required', 'مطلوب'],
    'confirmDelete': ['Delete this customer?', 'حذف هذا العميل؟'],
    'rowsPerPage': ['Rows per page', 'صفوف في الصفحة'],
    'of': ['of', 'من'],
    'noData': ['No data', 'لا توجد بيانات'],
    'theme': ['Theme', 'المظهر'],
    'light': ['Light', 'فاتح'],
    'dark': ['Dark', 'داكن'],
    'system': ['System', 'النظام'],
    'language': ['Language', 'اللغة'],
    'backup': ['Backup database', 'نسخ احتياطي لقاعدة البيانات'],
    'restore': ['Restore database', 'استعادة قاعدة البيانات'],
    'backupDone': ['Backup saved', 'تم حفظ النسخة الاحتياطية'],
    'restoreDone': ['Database restored', 'تمت استعادة قاعدة البيانات'],
    'restoreBad': ['Not a valid database file', 'الملف ليس قاعدة بيانات صالحة'],
    'exportData': ['Export data', 'تصدير البيانات'],
    'exportPdf': ['Export PDF', 'تصدير PDF'],
    'exportCsv': ['Export CSV', 'تصدير CSV'],
    'exportJson': ['Export JSON', 'تصدير JSON'],
    'exported': ['Exported', 'تم التصدير'],
    'dbPath': ['Database file', 'ملف قاعدة البيانات'],
    'dbVersion': ['Schema version', 'إصدار المخطط'],
    'error': ['Error', 'خطأ'],
  };

  String t(String k) => _t[k]?[ar ? 1 : 0] ?? k;
}

class _SDelegate extends LocalizationsDelegate<S> {
  const _SDelegate();
  @override
  bool isSupported(Locale l) => ['en', 'ar'].contains(l.languageCode);
  @override
  Future<S> load(Locale l) async => S(l);
  @override
  bool shouldReload(_SDelegate old) => false;
}
