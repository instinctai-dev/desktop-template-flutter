import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class Customer {
  final int? id;
  final String name, phone, email, city;
  final double balance;
  final bool active;
  final DateTime createdAt;
  Customer({
    this.id,
    required this.name,
    this.phone = '',
    this.email = '',
    this.city = '',
    this.balance = 0,
    this.active = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Customer.fromMap(Map<String, Object?> m) => Customer(
        id: m['id'] as int,
        name: m['name'] as String,
        phone: (m['phone'] as String?) ?? '',
        email: (m['email'] as String?) ?? '',
        city: (m['city'] as String?) ?? '',
        balance: ((m['balance'] as num?) ?? 0).toDouble(),
        active: (m['active'] as int? ?? 1) == 1,
        createdAt: DateTime.parse(m['created_at'] as String),
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'city': city,
        'balance': balance,
        'active': active ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
      };
}

class Stats {
  final int total, active, newThisMonth;
  final double balance;
  final List<MapEntry<String, int>> perMonth; // last 6 months, 'yyyy-MM'
  Stats(this.total, this.active, this.newThisMonth, this.balance, this.perMonth);
}

/// Ordered schema migrations. Add a new function to the list to bump the version.
final List<Future<void> Function(Database)> migrations = [
  // v1
  (db) async {
    await db.execute('''
      CREATE TABLE customers(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT,
        email TEXT,
        balance REAL NOT NULL DEFAULT 0,
        active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL
      )''');
  },
  // v2: add city + index on name
  (db) async {
    await db.execute('ALTER TABLE customers ADD COLUMN city TEXT');
    await db.execute('CREATE INDEX idx_customers_name ON customers(name)');
  },
];

class AppDb {
  AppDb._();
  static final AppDb instance = AppDb._();
  Database? _db;
  late String path;

  static const sortable = {'name', 'phone', 'email', 'city', 'balance', 'active', 'created_at'};

  Future<void> init() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final dir = await getApplicationSupportDirectory();
    await dir.create(recursive: true);
    path = p.join(dir.path, 'business_desk.db');
    await open();
  }

  Future<void> open() async {
    _db = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: migrations.length,
        onCreate: (db, v) async {
          for (final m in migrations) {
            await m(db);
          }
          await _seed(db);
        },
        onUpgrade: (db, from, to) async {
          for (var i = from; i < to; i++) {
            await migrations[i](db);
          }
        },
      ),
    );
  }

  Database get db => _db!;

  Future<int> schemaVersion() async =>
      (await db.rawQuery('PRAGMA user_version')).first.values.first as int;

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  Future<void> _seed(Database db) async {
    final names = ['Ahmed Hassan', 'Mona Ali', 'Omar Khaled', 'Sara Mahmoud', 'Youssef Adel', 'Nour Samir', 'Hany Fathy', 'Laila Ibrahim', 'Karim Nabil', 'Dina Tarek', 'محمد السيد', 'فاطمة الزهراء', 'مصطفى كمال', 'هبة الله', 'إسلام جمال'];
    final cities = ['Cairo', 'Alexandria', 'Giza', 'Mansoura', 'Tanta', 'دمنهور', 'أسيوط'];
    final now = DateTime.now();
    final b = db.batch();
    for (var i = 0; i < 30; i++) {
      final n = names[i % names.length] + (i >= names.length ? ' ${i ~/ names.length + 1}' : '');
      b.insert('customers', Customer(
        name: n,
        phone: '01${i % 3}${(10000000 + i * 1375319) % 90000000 + 10000000}',
        email: 'client$i@example.com',
        city: cities[i % cities.length],
        balance: ((i * 731) % 9000) - 1500.0,
        active: i % 5 != 0,
        createdAt: DateTime(now.year, now.month - (i % 6), 1 + (i % 27)),
      ).toMap());
    }
    await b.commit(noResult: true);
  }

  // ---- Customers CRUD ----
  (String, List<Object?>) _where(String q) {
    if (q.trim().isEmpty) return ('', []);
    final l = '%${q.trim()}%';
    return (' WHERE name LIKE ? OR phone LIKE ? OR email LIKE ? OR city LIKE ?', [l, l, l, l]);
  }

  Future<int> count(String q) async {
    final (w, a) = _where(q);
    final r = await db.rawQuery('SELECT COUNT(*) c FROM customers$w', a);
    return r.first['c'] as int;
  }

  Future<List<Customer>> page({
    String q = '',
    String sort = 'created_at',
    bool asc = false,
    int limit = 10,
    int offset = 0,
  }) async {
    final col = sortable.contains(sort) ? sort : 'created_at';
    final (w, a) = _where(q);
    final r = await db.rawQuery(
        'SELECT * FROM customers$w ORDER BY $col ${asc ? 'ASC' : 'DESC'}, id DESC LIMIT ? OFFSET ?',
        [...a, limit, offset]);
    return r.map(Customer.fromMap).toList();
  }

  Future<List<Customer>> all() async =>
      (await db.query('customers', orderBy: 'id')).map(Customer.fromMap).toList();

  Future<void> save(Customer c) async {
    if (c.id == null) {
      await db.insert('customers', c.toMap());
    } else {
      await db.update('customers', c.toMap(), where: 'id=?', whereArgs: [c.id]);
    }
  }

  Future<void> delete(int id) => db.delete('customers', where: 'id=?', whereArgs: [id]);

  Future<Stats> stats() async {
    final r = (await db.rawQuery(
            'SELECT COUNT(*) t, COALESCE(SUM(active),0) a, COALESCE(SUM(balance),0) b FROM customers'))
        .first;
    final now = DateTime.now();
    final months = [
      for (var i = 5; i >= 0; i--)
        '${DateTime(now.year, now.month - i, 1).year}-${DateTime(now.year, now.month - i, 1).month.toString().padLeft(2, '0')}'
    ];
    final rows = await db.rawQuery(
        "SELECT substr(created_at,1,7) m, COUNT(*) c FROM customers GROUP BY m");
    final map = {for (final x in rows) x['m'] as String: x['c'] as int};
    return Stats(
      r['t'] as int,
      (r['a'] as num).toInt(),
      map[months.last] ?? 0,
      (r['b'] as num).toDouble(),
      [for (final m in months) MapEntry(m, map[m] ?? 0)],
    );
  }

  // ---- Backup / restore (plain file copy of the SQLite DB) ----
  Future<void> backupTo(String dest) async {
    await db.execute('PRAGMA wal_checkpoint(FULL)');
    await File(path).copy(dest);
  }

  /// Returns false if [src] is not a valid SQLite database.
  Future<bool> restoreFrom(String src) async {
    final head = await File(src).openRead(0, 16).fold<List<int>>([], (a, b) => a..addAll(b));
    if (String.fromCharCodes(head) != 'SQLite format 3\u0000') return false;
    await close();
    final safety = File('$path.before-restore');
    if (await File(path).exists()) await File(path).copy(safety.path);
    for (final ext in ['-wal', '-shm']) {
      final f = File('$path$ext');
      if (await f.exists()) await f.delete();
    }
    await File(src).copy(path);
    await open(); // runs onUpgrade if the backup is from an older schema
    return true;
  }
}
