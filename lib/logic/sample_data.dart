import '../models/budget.dart';
import '../models/savings_goal.dart';
import '../models/transaction.dart';

/// Example data so that visitors can try the app. Amounts are in the user's
/// chosen currency and are invented.
List<Transaction> sampleTransactions(DateTime now) {
  final out = <Transaction>[];
  var n = 0;
  void add(int monthsAgo, int day, String title, double amount, TxType type, String category) {
    final month = DateTime(now.year, now.month - monthsAgo);
    final lastDay = DateTime(month.year, month.month + 1, 0).day;
    final date = DateTime(month.year, month.month, day.clamp(1, lastDay), 12);
    if (date.isAfter(now)) return;
    out.add(Transaction(id: 'sample-${n++}', title: title, amount: amount, type: type, category: category, date: date));
  }

  for (var m = 0; m < 6; m++) {
    add(m, 1, 'Salary', 18000, TxType.income, 'salary');
    add(m, 2, 'Rent', 6000, TxType.expense, 'housing');
    add(m, 5, 'Groceries', 1800 + m * 90, TxType.expense, 'food');
    add(m, 9, 'Electricity and water', 650, TxType.expense, 'bills');
    add(m, 12, 'Ride to work', 420, TxType.expense, 'transport');
    add(m, 16, 'Restaurant', 900 - m * 40, TxType.expense, 'food');
    add(m, 20, 'Mobile data', 350, TxType.expense, 'bills');
    add(m, 24, 'Clothes', m.isEven ? 1500 : 600, TxType.expense, 'shopping');
    if (m % 2 == 1) add(m, 18, 'Freelance website', 4000, TxType.income, 'freelance');
    if (m % 3 == 0) add(m, 27, 'Cinema', 300, TxType.expense, 'entertainment');
  }
  final today = DateTime(now.year, now.month, now.day, 9);
  out.add(Transaction(id: 'sample-${n++}', title: 'Coffee', amount: 120, type: TxType.expense, category: 'food', date: today));
  out.add(
    Transaction(
      id: 'sample-${n++}',
      title: 'Online course',
      amount: 750,
      type: TxType.expense,
      category: 'education',
      date: today.subtract(const Duration(days: 3)),
    ),
  );
  return out;
}

const sampleBudgets = [
  Budget(category: 'food', limit: 3000),
  Budget(category: 'shopping', limit: 1500),
  Budget(category: 'transport', limit: 800),
  Budget(category: 'entertainment', limit: 500),
];

const sampleGoals = [SavingsGoal(id: 'sample-goal', name: 'New laptop', target: 60000, saved: 21000)];
