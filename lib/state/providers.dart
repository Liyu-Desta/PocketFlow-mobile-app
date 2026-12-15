import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local_store.dart';
import '../logic/sample_data.dart';
import '../logic/finance.dart';
import '../models/app_settings.dart';
import '../models/budget.dart';
import '../models/savings_goal.dart';
import '../models/transaction.dart';

final storeProvider = Provider<LocalStore>((ref) => throw UnimplementedError('Override storeProvider'));

/// The current time. Tests override it to get stable dates.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final _random = Random();
String newId() => '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}${_random.nextInt(1 << 20).toRadixString(36)}';

class TransactionsNotifier extends Notifier<List<Transaction>> {
  LocalStore get _store => ref.read(storeProvider);

  @override
  List<Transaction> build() => _sorted(_store.all(Boxes.transactions).map(Transaction.fromJson));

  List<Transaction> _sorted(Iterable<Transaction> items) => items.toList()..sort((a, b) => b.date.compareTo(a.date));

  Future<void> save(Transaction t) async {
    state = _sorted([...state.where((x) => x.id != t.id), t]);
    await _store.put(Boxes.transactions, t.id, t.toJson());
  }

  Future<void> remove(String id) async {
    state = state.where((x) => x.id != id).toList();
    await _store.delete(Boxes.transactions, id);
  }

  Future<void> replaceAll(List<Transaction> items) async {
    state = _sorted(items);
    await _store.clear(Boxes.transactions);
    for (final t in items) {
      await _store.put(Boxes.transactions, t.id, t.toJson());
    }
  }
}

final transactionsProvider = NotifierProvider<TransactionsNotifier, List<Transaction>>(TransactionsNotifier.new);

class BudgetsNotifier extends Notifier<List<Budget>> {
  LocalStore get _store => ref.read(storeProvider);

  @override
  List<Budget> build() => _store.all(Boxes.budgets).map(Budget.fromJson).toList();

  Future<void> save(Budget b) async {
    state = [...state.where((x) => x.id != b.id), b];
    await _store.put(Boxes.budgets, b.id, b.toJson());
  }

  Future<void> remove(String category) async {
    state = state.where((x) => x.category != category).toList();
    await _store.delete(Boxes.budgets, category);
  }

  Future<void> replaceAll(List<Budget> items) async {
    state = [...items];
    await _store.clear(Boxes.budgets);
    for (final b in items) {
      await _store.put(Boxes.budgets, b.id, b.toJson());
    }
  }
}

final budgetsProvider = NotifierProvider<BudgetsNotifier, List<Budget>>(BudgetsNotifier.new);

class GoalsNotifier extends Notifier<List<SavingsGoal>> {
  LocalStore get _store => ref.read(storeProvider);

  @override
  List<SavingsGoal> build() => _store.all(Boxes.goals).map(SavingsGoal.fromJson).toList();

  Future<void> save(SavingsGoal g) async {
    final i = state.indexWhere((x) => x.id == g.id);
    state = i < 0 ? [...state, g] : ([...state]..[i] = g);
    await _store.put(Boxes.goals, g.id, g.toJson());
  }

  Future<void> remove(String id) async {
    state = state.where((x) => x.id != id).toList();
    await _store.delete(Boxes.goals, id);
  }

  Future<void> replaceAll(List<SavingsGoal> items) async {
    state = [...items];
    await _store.clear(Boxes.goals);
    for (final g in items) {
      await _store.put(Boxes.goals, g.id, g.toJson());
    }
  }
}

final goalsProvider = NotifierProvider<GoalsNotifier, List<SavingsGoal>>(GoalsNotifier.new);

class SettingsNotifier extends Notifier<AppSettings> {
  static const _key = 'app';
  LocalStore get _store => ref.read(storeProvider);

  @override
  AppSettings build() {
    final saved = _store.all(Boxes.settings);
    return saved.isEmpty ? const AppSettings() : AppSettings.fromJson(saved.first);
  }

  Future<void> update(AppSettings s) async {
    state = s;
    await _store.put(Boxes.settings, _key, s.toJson());
  }

  Future<void> setName(String name) => update(state.copyWith(name: name.trim()));
  Future<void> setCurrency(String code) => update(state.copyWith(currency: code));
  Future<void> setThemeMode(ThemeMode mode) => update(state.copyWith(themeMode: mode));
  Future<void> setOpeningBalance(double value) => update(state.copyWith(openingBalance: value));
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

final currencyProvider = Provider<Currency>((ref) => currencyByCode(ref.watch(settingsProvider).currency));

/// The user's total balance: the money they had before, plus all income,
/// minus all expenses.
final totalBalanceProvider = Provider<double>(
  (ref) => ref.watch(settingsProvider.select((s) => s.openingBalance)) + balance(ref.watch(transactionsProvider)),
);

/// Data actions that touch several lists at once.
class DataActions {
  DataActions(this.ref);
  final Ref ref;

  Future<void> loadSampleData() async {
    final now = ref.read(clockProvider)();
    await ref.read(transactionsProvider.notifier).replaceAll(sampleTransactions(now));
    await ref.read(budgetsProvider.notifier).replaceAll(sampleBudgets);
    await ref.read(goalsProvider.notifier).replaceAll(sampleGoals);
  }

  /// Sets the total balance to [amount] (the money the user has now), keeping
  /// all transactions as they are.
  Future<void> setBalance(double amount) =>
      ref.read(settingsProvider.notifier).setOpeningBalance(amount - balance(ref.read(transactionsProvider)));

  Future<void> clearAll() async {
    await ref.read(settingsProvider.notifier).setOpeningBalance(0);
    await ref.read(transactionsProvider.notifier).replaceAll(const []);
    await ref.read(budgetsProvider.notifier).replaceAll(const []);
    await ref.read(goalsProvider.notifier).replaceAll(const []);
  }
}

final dataActionsProvider = Provider<DataActions>(DataActions.new);
