import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocketflow/app.dart';
import 'package:pocketflow/data/local_store.dart';
import 'package:pocketflow/models/transaction.dart';
import 'package:pocketflow/state/providers.dart';

final fixedNow = DateTime(2026, 12, 14, 10);

Transaction tx(
  String id,
  double amount, {
  TxType type = TxType.expense,
  String category = 'food',
  DateTime? date,
  String title = '',
}) => Transaction(id: id, title: title, amount: amount, type: type, category: category, date: date ?? fixedNow);

ProviderContainer makeContainer({LocalStore? store}) => ProviderContainer(
  overrides: [storeProvider.overrideWithValue(store ?? MemoryStore()), clockProvider.overrideWithValue(() => fixedNow)],
);

Widget testApp(LocalStore store) => ProviderScope(
  overrides: [storeProvider.overrideWithValue(store), clockProvider.overrideWithValue(() => fixedNow)],
  child: const PocketFlowApp(),
);
