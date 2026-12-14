import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/local_store.dart';
import 'logic/sample_data.dart';
import 'state/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await HiveStore.open();
  if (kIsWeb && Uri.base.queryParameters.containsKey('demo')) {
    await _fillWithExamplesIfEmpty(store);
  }
  runApp(ProviderScope(overrides: [storeProvider.overrideWithValue(store)], child: const PocketFlowApp()));
}

/// Opening the web version with `?demo` shows example data to first-time
/// visitors, so they do not start with an empty app. Existing data is kept.
Future<void> _fillWithExamplesIfEmpty(LocalStore store) async {
  if (store.all(Boxes.transactions).isNotEmpty) return;
  for (final t in sampleTransactions(DateTime.now())) {
    await store.put(Boxes.transactions, t.id, t.toJson());
  }
  for (final b in sampleBudgets) {
    await store.put(Boxes.budgets, b.id, b.toJson());
  }
  for (final g in sampleGoals) {
    await store.put(Boxes.goals, g.id, g.toJson());
  }
}
