import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/local_store.dart';
import 'state/providers.dart';

/// Every new user, on the web and on Android, starts with an empty app and
/// a balance of 0. Example data is only loaded when the user taps
/// "Load example data".
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await HiveStore.open();
  runApp(ProviderScope(overrides: [storeProvider.overrideWithValue(store)], child: const PocketFlowApp()));
}
