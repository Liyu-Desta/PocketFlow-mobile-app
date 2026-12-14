import 'package:intl/intl.dart';

import '../models/category.dart';
import '../models/transaction.dart';

/// Builds a CSV file of [txs]. Text cells that a spreadsheet could run as a
/// formula are prefixed with an apostrophe.
String transactionsToCsv(Iterable<Transaction> txs, String currencyCode) {
  final dateFormat = DateFormat('yyyy-MM-dd');
  final rows = <List<String>>[
    ['Date', 'Type', 'Title', 'Category', 'Amount ($currencyCode)', 'Note'],
    for (final t in txs)
      [
        dateFormat.format(t.date),
        t.isExpense ? 'Expense' : 'Income',
        _safeText(t.title),
        categoryById(t.category).label,
        t.signedAmount.toStringAsFixed(2),
        _safeText(t.note),
      ],
  ];
  return '${rows.map((r) => r.map(_escape).join(',')).join('\r\n')}\r\n';
}

String _safeText(String s) => RegExp(r'^[=+\-@\t\r]').hasMatch(s) ? "'$s" : s;

String _escape(String s) => RegExp(r'[",\r\n]').hasMatch(s) ? '"${s.replaceAll('"', '""')}"' : s;
