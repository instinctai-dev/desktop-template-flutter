import 'dart:async';
import 'package:flutter/material.dart';
import '../db.dart';
import '../l10n.dart';

class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});
  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  final db = AppDb.instance;
  List<Customer> rows = [];
  int total = 0, pageIdx = 0, pageSize = 10;
  String q = '', sort = 'created_at';
  bool asc = false;
  Timer? _deb;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    _deb?.cancel();
    super.dispose();
  }

  Future<void> load() async {
    total = await db.count(q);
    final maxPage = total == 0 ? 0 : (total - 1) ~/ pageSize;
    if (pageIdx > maxPage) pageIdx = maxPage;
    rows = await db.page(q: q, sort: sort, asc: asc, limit: pageSize, offset: pageIdx * pageSize);
    if (mounted) setState(() {});
  }

  void _sort(String col) {
    if (sort == col) {
      asc = !asc;
    } else {
      sort = col;
      asc = true;
    }
    load();
  }

  Future<void> _edit([Customer? c]) async {
    final saved = await showDialog<Customer>(context: context, builder: (_) => _CustomerDialog(c));
    if (saved != null) {
      await db.save(saved);
      load();
    }
  }

  Future<void> _delete(Customer c) async {
    final s = S.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('confirmDelete')),
        content: Text(c.name),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(s.t('delete'))),
        ],
      ),
    );
    if (ok == true) {
      await db.delete(c.id!);
      load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cols = ['name', 'phone', 'email', 'city', 'balance', 'active'];
    final sortIdx = cols.indexOf(sort);
    final from = total == 0 ? 0 : pageIdx * pageSize + 1;
    final to = (pageIdx * pageSize + rows.length);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(s.t('customers'), style: Theme.of(context).textTheme.headlineMedium),
          const Spacer(),
          SizedBox(
            width: 340,
            child: TextField(
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: s.t('search'), border: const OutlineInputBorder(), isDense: true),
              onChanged: (v) {
                _deb?.cancel();
                _deb = Timer(const Duration(milliseconds: 250), () {
                  q = v;
                  pageIdx = 0;
                  load();
                });
              },
            ),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(onPressed: () => _edit(), icon: const Icon(Icons.add), label: Text(s.t('add'))),
        ]),
        const SizedBox(height: 12),
        Expanded(
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: rows.isEmpty
                ? Center(child: Text(s.t('noData')))
                : SingleChildScrollView(
                    child: SizedBox(
                      width: double.infinity,
                      child: DataTable(
                        sortColumnIndex: sortIdx < 0 ? null : sortIdx,
                        sortAscending: asc,
                        columns: [
                          for (final c in cols)
                            DataColumn(label: Text(s.t(c)), numeric: c == 'balance', onSort: (_, __) => _sort(c)),
                          const DataColumn(label: Text('')),
                        ],
                        rows: [
                          for (final c in rows)
                            DataRow(cells: [
                              DataCell(Text(c.name)),
                              DataCell(Text(c.phone)),
                              DataCell(Text(c.email)),
                              DataCell(Text(c.city)),
                              DataCell(Text(c.balance.toStringAsFixed(2))),
                              DataCell(Icon(c.active ? Icons.check_circle : Icons.cancel_outlined, color: c.active ? Colors.green : Colors.grey, size: 18)),
                              DataCell(Row(mainAxisSize: MainAxisSize.min, children: [
                                IconButton(tooltip: s.t('edit'), icon: const Icon(Icons.edit, size: 18), onPressed: () => _edit(c)),
                                IconButton(tooltip: s.t('delete'), icon: const Icon(Icons.delete_outline, size: 18), onPressed: () => _delete(c)),
                              ])),
                            ]),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          Text('${s.t('rowsPerPage')}: '),
          DropdownButton<int>(
            value: pageSize,
            items: [for (final n in [5, 10, 25, 50]) DropdownMenuItem(value: n, child: Text('$n'))],
            onChanged: (v) {
              pageSize = v!;
              pageIdx = 0;
              load();
            },
          ),
          const SizedBox(width: 16),
          Text('$from-$to ${s.t('of')} $total'),
          IconButton(icon: const Icon(Icons.chevron_left), onPressed: pageIdx > 0 ? () { pageIdx--; load(); } : null),
          IconButton(icon: const Icon(Icons.chevron_right), onPressed: to < total ? () { pageIdx++; load(); } : null),
        ]),
      ]),
    );
  }
}

class _CustomerDialog extends StatefulWidget {
  final Customer? c;
  const _CustomerDialog(this.c);
  @override
  State<_CustomerDialog> createState() => _CustomerDialogState();
}

class _CustomerDialogState extends State<_CustomerDialog> {
  final form = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.c?.name);
  late final phone = TextEditingController(text: widget.c?.phone);
  late final email = TextEditingController(text: widget.c?.email);
  late final city = TextEditingController(text: widget.c?.city);
  late final balance = TextEditingController(text: (widget.c?.balance ?? 0).toString());
  late bool active = widget.c?.active ?? true;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    Widget f(TextEditingController c, String k, {bool req = false, bool num = false}) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: TextFormField(
            controller: c,
            keyboardType: num ? const TextInputType.numberWithOptions(decimal: true, signed: true) : null,
            decoration: InputDecoration(labelText: s.t(k), border: const OutlineInputBorder()),
            validator: (v) {
              if (req && (v == null || v.trim().isEmpty)) return s.t('required');
              if (num && double.tryParse(v ?? '') == null) return s.t('required');
              return null;
            },
          ),
        );
    return AlertDialog(
      title: Text(widget.c == null ? s.t('add') : s.t('edit')),
      content: SizedBox(
        width: 420,
        child: Form(
          key: form,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              f(name, 'name', req: true),
              f(phone, 'phone'),
              f(email, 'email'),
              f(city, 'city'),
              f(balance, 'balance', num: true),
              SwitchListTile(title: Text(s.t('active')), value: active, onChanged: (v) => setState(() => active = v)),
            ]),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(s.t('cancel'))),
        FilledButton(
          onPressed: () {
            if (!form.currentState!.validate()) return;
            Navigator.pop(
              context,
              Customer(
                id: widget.c?.id,
                name: name.text.trim(),
                phone: phone.text.trim(),
                email: email.text.trim(),
                city: city.text.trim(),
                balance: double.parse(balance.text),
                active: active,
                createdAt: widget.c?.createdAt,
              ),
            );
          },
          child: Text(s.t('save')),
        ),
      ],
    );
  }
}
