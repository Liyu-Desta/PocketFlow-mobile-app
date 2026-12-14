import 'dart:convert';

import 'package:hive_ce_flutter/hive_ce_flutter.dart';

/// Key-value storage for the app. Reads are synchronous so that state can be
/// built straight from disk; writes are asynchronous.
abstract class LocalStore {
  List<Map<String, dynamic>> all(String box);
  Future<void> put(String box, String id, Map<String, dynamic> value);
  Future<void> delete(String box, String id);
  Future<void> clear(String box);
}

class Boxes {
  static const transactions = 'transactions';
  static const budgets = 'budgets';
  static const goals = 'goals';
  static const settings = 'settings';
  static const all = [transactions, budgets, goals, settings];
}

class HiveStore implements LocalStore {
  HiveStore._();

  static Future<HiveStore> open() async {
    await Hive.initFlutter('pocketflow');
    for (final name in Boxes.all) {
      await Hive.openBox<String>(name);
    }
    return HiveStore._();
  }

  Box<String> _box(String name) => Hive.box<String>(name);

  @override
  List<Map<String, dynamic>> all(String box) {
    final out = <Map<String, dynamic>>[];
    for (final raw in _box(box).values) {
      try {
        out.add(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        // Skip a damaged record instead of failing to start the app.
      }
    }
    return out;
  }

  @override
  Future<void> put(String box, String id, Map<String, dynamic> value) => _box(box).put(id, jsonEncode(value));

  @override
  Future<void> delete(String box, String id) => _box(box).delete(id);

  @override
  Future<void> clear(String box) => _box(box).clear();
}

class MemoryStore implements LocalStore {
  final _data = <String, Map<String, Map<String, dynamic>>>{};

  @override
  List<Map<String, dynamic>> all(String box) => [...?_data[box]?.values];

  @override
  Future<void> put(String box, String id, Map<String, dynamic> value) async => (_data[box] ??= {})[id] = value;

  @override
  Future<void> delete(String box, String id) async => _data[box]?.remove(id);

  @override
  Future<void> clear(String box) async => _data.remove(box);
}
