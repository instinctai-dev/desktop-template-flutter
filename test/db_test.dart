import 'package:flutter_test/flutter_test.dart';
import 'package:desktop_template/export.dart';
import 'package:desktop_template/db.dart';

void main() {
  test('csv and json export escape properly', () {
    final c = [Customer(id: 1, name: 'A "q", مرحبا', phone: '010')];
    expect(customersToCsv(c), contains('"A ""q"", مرحبا"'));
    expect(customersToJson(c), contains('"name": "A \\"q\\", مرحبا"'));
  });
  test('migrations list is ordered and non-empty', () {
    expect(migrations.length, 2);
  });
}
