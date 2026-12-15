import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketflow/data/local_store.dart';
import 'package:pocketflow/models/budget.dart';
import 'package:pocketflow/models/savings_goal.dart';
import 'package:pocketflow/models/transaction.dart';
import 'package:pocketflow/state/providers.dart';

import 'helpers.dart';

void main() {
  test('transactions are saved, sorted newest first and survive a restart', () async {
    final store = MemoryStore();
    final c1 = makeContainer(store: store);
    final n = c1.read(transactionsProvider.notifier);
    await n.save(tx('old', 10, date: DateTime(2026, 1, 1)));
    await n.save(tx('new', 20, date: DateTime(2026, 6, 1)));
    expect(c1.read(transactionsProvider).map((t) => t.id), ['new', 'old']);
    c1.dispose();

    final c2 = makeContainer(store: store);
    expect(c2.read(transactionsProvider).map((t) => t.id), ['new', 'old']);
    c2.dispose();
  });

  test('saving with the same id edits instead of adding', () async {
    final c = makeContainer();
    final n = c.read(transactionsProvider.notifier);
    await n.save(tx('a', 10));
    await n.save(tx('a', 99, title: 'Edited'));
    expect(c.read(transactionsProvider), hasLength(1));
    expect(c.read(transactionsProvider).single.amount, 99);
    await n.remove('a');
    expect(c.read(transactionsProvider), isEmpty);
    c.dispose();
  });

  test('one budget per category', () async {
    final c = makeContainer();
    final n = c.read(budgetsProvider.notifier);
    await n.save(const Budget(category: 'food', limit: 100));
    await n.save(const Budget(category: 'food', limit: 250));
    expect(c.read(budgetsProvider).single.limit, 250);
    c.dispose();
  });

  test('settings are saved and the currency follows them', () async {
    final store = MemoryStore();
    final c1 = makeContainer(store: store);
    expect(c1.read(currencyProvider).code, 'ETB');
    await c1.read(settingsProvider.notifier).setCurrency('USD');
    await c1.read(settingsProvider.notifier).setThemeMode(ThemeMode.dark);
    await c1.read(settingsProvider.notifier).setName('  Liya  ');
    c1.dispose();

    final c2 = makeContainer(store: store);
    expect(c2.read(currencyProvider).symbol, r'$');
    expect(c2.read(settingsProvider).themeMode, ThemeMode.dark);
    expect(c2.read(settingsProvider).name, 'Liya');
    c2.dispose();
  });

  test('example data loads and clear all removes everything', () async {
    final c = makeContainer();
    await c.read(dataActionsProvider).loadSampleData();
    final txs = c.read(transactionsProvider);
    expect(txs, isNotEmpty);
    expect(txs.every((t) => !t.date.isAfter(fixedNow)), isTrue, reason: 'no example is in the future');
    expect(c.read(budgetsProvider), isNotEmpty);
    expect(c.read(goalsProvider), isNotEmpty);

    await c.read(dataActionsProvider).clearAll();
    expect(c.read(transactionsProvider), isEmpty);
    expect(c.read(budgetsProvider), isEmpty);
    expect(c.read(goalsProvider), isEmpty);
    c.dispose();
  });

  test('models round-trip through JSON', () {
    final t = tx('x', 12.34, type: TxType.income, category: 'gift', title: 'Birthday');
    final back = Transaction.fromJson(t.toJson());
    expect(
      [back.id, back.amount, back.type, back.category, back.title, back.date],
      [t.id, t.amount, t.type, t.category, t.title, t.date],
    );
    const g = SavingsGoal(id: 'g', name: 'Laptop', target: 100, saved: 150);
    expect(SavingsGoal.fromJson(g.toJson()).progress, 1, reason: 'progress is capped at 100%');
  });

  test('the user sets their balance; income and spending are added to it', () async {
    final store = MemoryStore();
    final c = makeContainer(store: store);
    expect(c.read(totalBalanceProvider), 0, reason: 'a new user starts at 0');

    await c.read(dataActionsProvider).setBalance(5000);
    expect(c.read(totalBalanceProvider), 5000);

    await c.read(transactionsProvider.notifier).save(tx('a', 1200, type: TxType.income, category: 'salary'));
    await c.read(transactionsProvider.notifier).save(tx('b', 200));
    expect(c.read(totalBalanceProvider), 6000);

    await c.read(dataActionsProvider).setBalance(5500);
    expect(c.read(totalBalanceProvider), 5500, reason: 'setting it again keeps the transactions');
    expect(c.read(transactionsProvider), hasLength(2));

    final restarted = makeContainer(store: store);
    expect(restarted.read(totalBalanceProvider), 5500, reason: 'it is saved');

    await restarted.read(dataActionsProvider).clearAll();
    expect(restarted.read(totalBalanceProvider), 0, reason: 'clear all starts again from 0');
  });
}
