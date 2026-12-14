import 'package:flutter_test/flutter_test.dart';
import 'package:pocketflow/logic/csv_export.dart';
import 'package:pocketflow/models/transaction.dart';

import 'helpers.dart';

void main() {
  test('writes a header and one row per transaction', () {
    final csv = transactionsToCsv([
      tx('1', 12.5, title: 'Lunch', date: DateTime(2026, 12, 1)),
      tx('2', 1000, type: TxType.income, category: 'salary', title: 'Pay', date: DateTime(2026, 12, 2)),
    ], 'ETB');
    final lines = csv.trim().split('\r\n');
    expect(lines.first, 'Date,Type,Title,Category,Amount (ETB),Note');
    expect(lines[1], '2026-12-01,Expense,Lunch,Food,-12.50,');
    expect(lines[2], '2026-12-02,Income,Pay,Salary,1000.00,');
  });

  test('quotes commas, quotes and new lines', () {
    final csv = transactionsToCsv([tx('1', 5, title: 'Tea, "large"\nwith milk')], 'USD');
    expect(csv, contains('"Tea, ""large""\nwith milk"'));
  });

  test('stops spreadsheet formulas from running', () {
    final csv = transactionsToCsv([tx('1', 5, title: '=HYPERLINK("x")')], 'USD');
    expect(csv, contains("\"'=HYPERLINK(\"\"x\"\")\""));
    expect(csv, isNot(contains(',=HYPERLINK')));
  });
}
