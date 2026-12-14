import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/category.dart';
import '../models/transaction.dart';
import '../state/providers.dart';
import '../widgets/common.dart';

enum _Filter { all, expense, income }

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  _Filter _filter = _Filter.all;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(transactionsProvider);
    final q = _query.toLowerCase();
    final txs = all.where((t) {
      if (_filter == _Filter.expense && !t.isExpense) return false;
      if (_filter == _Filter.income && t.isExpense) return false;
      if (q.isEmpty) return true;
      return t.title.toLowerCase().contains(q) ||
          t.note.toLowerCase().contains(q) ||
          categoryById(t.category).label.toLowerCase().contains(q);
    }).toList();

    final groups = <DateTime, List<Transaction>>{};
    for (final t in txs) {
      (groups[DateTime(t.date.year, t.date.month)] ??= []).add(t);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('All transactions')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
            children: [
              TextField(
                decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search title, note or category'),
                onChanged: (v) => setState(() => _query = v.trim()),
              ),
              const SizedBox(height: 12),
              SegmentedButton<_Filter>(
                segments: const [
                  ButtonSegment(value: _Filter.all, label: Text('All')),
                  ButtonSegment(value: _Filter.expense, label: Text('Expenses')),
                  ButtonSegment(value: _Filter.income, label: Text('Income')),
                ],
                selected: {_filter},
                onSelectionChanged: (s) => setState(() => _filter = s.first),
              ),
              if (txs.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 24),
                  child: EmptyState(icon: Icons.search_off, title: 'Nothing found', message: 'Try another search or filter.'),
                ),
              for (final entry in groups.entries) ...[
                SectionHeader(DateFormat('MMMM y').format(entry.key)),
                for (final t in entry.value)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Dismissible(
                      key: ValueKey(t.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.error,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.onError),
                      ),
                      onDismissed: (_) => _deleteWithUndo(t),
                      child: TransactionTile(t),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _deleteWithUndo(Transaction t) {
    final notifier = ref.read(transactionsProvider.notifier);
    notifier.remove(t.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Transaction deleted'),
          action: SnackBarAction(label: 'Undo', onPressed: () => notifier.save(t)),
        ),
      );
  }
}
