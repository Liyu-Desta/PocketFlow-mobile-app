import '../models/transaction.dart';

DateTime monthStart(DateTime d) => DateTime(d.year, d.month);
DateTime addMonths(DateTime d, int months) => DateTime(d.year, d.month + months);
DateTime dayStart(DateTime d) => DateTime(d.year, d.month, d.day);

bool inRange(DateTime d, DateTime start, DateTime end) => !d.isBefore(start) && d.isBefore(end);

class Totals {
  const Totals(this.income, this.expense);
  final double income;
  final double expense;
  double get net => income - expense;
}

double balance(Iterable<Transaction> txs) => txs.fold(0.0, (sum, t) => sum + t.signedAmount);

/// Income and expense for [start] (inclusive) to [end] (exclusive).
Totals totalsBetween(Iterable<Transaction> txs, DateTime start, DateTime end) {
  var income = 0.0, expense = 0.0;
  for (final t in txs) {
    if (!inRange(t.date, start, end)) continue;
    if (t.isExpense) {
      expense += t.amount;
    } else {
      income += t.amount;
    }
  }
  return Totals(income, expense);
}

Totals monthTotals(Iterable<Transaction> txs, DateTime now) => totalsBetween(txs, monthStart(now), addMonths(now, 1));

/// Spending per category, largest first.
List<MapEntry<String, double>> spendingByCategory(Iterable<Transaction> txs, DateTime start, DateTime end) {
  final sums = <String, double>{};
  for (final t in txs) {
    if (t.isExpense && inRange(t.date, start, end)) {
      sums[t.category] = (sums[t.category] ?? 0) + t.amount;
    }
  }
  return sums.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
}

int countInCategory(Iterable<Transaction> txs, String category, DateTime start, DateTime end) =>
    txs.where((t) => t.isExpense && t.category == category && inRange(t.date, start, end)).length;

class MonthSummary {
  const MonthSummary(this.month, this.totals);
  final DateTime month;
  final Totals totals;
}

/// The last [count] months, oldest first, ending with the month of [now].
List<MonthSummary> recentMonths(Iterable<Transaction> txs, DateTime now, int count) => [
  for (var i = count - 1; i >= 0; i--)
    MonthSummary(addMonths(now, -i), totalsBetween(txs, addMonths(now, -i), addMonths(now, -i + 1))),
];

enum BudgetStatus { safe, warning, reached }

/// Safe below 75% of the limit, a warning from 75%, reached at 100%.
BudgetStatus budgetStatus(double spent, double limit) {
  if (limit <= 0 || spent >= limit) return BudgetStatus.reached;
  if (spent >= limit * 0.75) return BudgetStatus.warning;
  return BudgetStatus.safe;
}

/// Days left in the month of [now], counting today.
int daysLeftInMonth(DateTime now) => DateTime(now.year, now.month + 1, 0).day - now.day + 1;

/// Percentage change in spending over the last 7 days compared with the 7 days
/// before. Null when there was no spending in the earlier week.
double? weeklySpendingChange(Iterable<Transaction> txs, DateTime now) {
  final end = dayStart(now).add(const Duration(days: 1));
  final mid = end.subtract(const Duration(days: 7));
  final start = mid.subtract(const Duration(days: 7));
  final thisWeek = totalsBetween(txs, mid, end).expense;
  final lastWeek = totalsBetween(txs, start, mid).expense;
  if (lastWeek == 0) return null;
  return (thisWeek - lastWeek) / lastWeek * 100;
}

enum Period { thisMonth, last3Months, thisYear }

extension PeriodRange on Period {
  String get label => switch (this) {
    Period.thisMonth => 'This month',
    Period.last3Months => '3 months',
    Period.thisYear => 'This year',
  };

  /// The period's start and end (exclusive) for [now].
  (DateTime, DateTime) range(DateTime now) => switch (this) {
    Period.thisMonth => (monthStart(now), addMonths(now, 1)),
    Period.last3Months => (addMonths(now, -2), addMonths(now, 1)),
    Period.thisYear => (DateTime(now.year), DateTime(now.year + 1)),
  };

  /// The period of the same kind just before this one.
  (DateTime, DateTime) previousRange(DateTime now) => switch (this) {
    Period.thisMonth => (addMonths(now, -1), monthStart(now)),
    Period.last3Months => (addMonths(now, -5), addMonths(now, -2)),
    Period.thisYear => (DateTime(now.year - 1), DateTime(now.year)),
  };
}

/// Percentage change from [previous] to [current], or null when [previous] is 0.
double? percentChange(double current, double previous) => previous == 0 ? null : (current - previous) / previous * 100;
