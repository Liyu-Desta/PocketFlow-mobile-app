import 'package:flutter_test/flutter_test.dart';
import 'package:pocketflow/logic/finance.dart';
import 'package:pocketflow/models/transaction.dart';

import 'helpers.dart';

void main() {
  final now = DateTime(2026, 12, 14, 10);

  group('balance and totals', () {
    final txs = [
      tx('1', 1000, type: TxType.income, category: 'salary', date: DateTime(2026, 12, 1)),
      tx('2', 200, date: DateTime(2026, 12, 3)),
      tx('3', 50, category: 'transport', date: DateTime(2026, 11, 30, 23, 59)),
      tx('4', 300, type: TxType.income, category: 'gift', date: DateTime(2026, 11, 15)),
    ];

    test('balance adds income and subtracts expenses over all time', () {
      expect(balance(txs), 1000 - 200 - 50 + 300);
    });

    test('month totals include only the current month', () {
      final t = monthTotals(txs, now);
      expect(t.income, 1000);
      expect(t.expense, 200);
      expect(t.net, 800);
    });

    test('the last minute of a month belongs to that month', () {
      final nov = totalsBetween(txs, DateTime(2026, 11), DateTime(2026, 12));
      expect(nov.expense, 50);
      expect(nov.income, 300);
    });

    test('empty list gives zeros', () {
      expect(balance(const []), 0);
      expect(monthTotals(const [], now).expense, 0);
    });
  });

  test('spending by category is sorted largest first and ignores income', () {
    final txs = [
      tx('1', 100, category: 'food'),
      tx('2', 400, category: 'housing'),
      tx('3', 50, category: 'food'),
      tx('4', 999, type: TxType.income, category: 'salary'),
    ];
    final result = spendingByCategory(txs, DateTime(2026, 12), DateTime(2027));
    expect(result.map((e) => e.key), ['housing', 'food']);
    expect(result.last.value, 150);
  });

  test('recent months returns oldest first and crosses the year boundary', () {
    final txs = [tx('1', 70, date: DateTime(2026, 7, 10)), tx('2', 20, date: DateTime(2026, 12, 2))];
    final months = recentMonths(txs, DateTime(2027, 1, 5), 6);
    expect(months.map((m) => '${m.month.year}-${m.month.month}'), [
      '2026-8',
      '2026-9',
      '2026-10',
      '2026-11',
      '2026-12',
      '2027-1',
    ]);
    expect(months[4].totals.expense, 20);
    expect(months.every((m) => m.month != DateTime(2026, 7)), isTrue);
  });

  group('budget status', () {
    test('safe below 75%', () => expect(budgetStatus(74, 100), BudgetStatus.safe));
    test('warning from 75%', () => expect(budgetStatus(75, 100), BudgetStatus.warning));
    test('reached at 100%', () => expect(budgetStatus(100, 100), BudgetStatus.reached));
    test('reached when over', () => expect(budgetStatus(130, 100), BudgetStatus.reached));
    test('a zero limit counts as reached', () => expect(budgetStatus(0, 0), BudgetStatus.reached));
  });

  test('days left in month counts today', () {
    expect(daysLeftInMonth(DateTime(2026, 12, 14)), 18);
    expect(daysLeftInMonth(DateTime(2026, 12, 31)), 1);
    expect(daysLeftInMonth(DateTime(2028, 2, 1)), 29);
  });

  group('weekly change', () {
    test('compares the last 7 days with the 7 before', () {
      final txs = [tx('1', 80, date: DateTime(2026, 12, 12)), tx('2', 100, date: DateTime(2026, 12, 4))];
      expect(weeklySpendingChange(txs, now), closeTo(-20, 0.001));
    });

    test('is null when nothing was spent the week before', () {
      expect(weeklySpendingChange([tx('1', 80)], now), isNull);
    });
  });

  test('period ranges', () {
    final (s1, e1) = Period.last3Months.range(now);
    expect(s1, DateTime(2026, 10));
    expect(e1, DateTime(2027));
    final (s2, e2) = Period.last3Months.previousRange(now);
    expect(s2, DateTime(2026, 7));
    expect(e2, DateTime(2026, 10));
    expect(Period.thisYear.range(now), (DateTime(2026), DateTime(2027)));
  });

  test('percent change', () {
    expect(percentChange(150, 100), 50);
    expect(percentChange(50, 0), isNull);
  });
}
