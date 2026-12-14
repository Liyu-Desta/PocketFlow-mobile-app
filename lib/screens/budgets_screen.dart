import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logic/finance.dart';
import '../models/budget.dart';
import '../models/category.dart';
import '../state/providers.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/goal_sheet.dart';

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgets = ref.watch(budgetsProvider);
    final goals = ref.watch(goalsProvider);
    final txs = ref.watch(transactionsProvider);
    final currency = ref.watch(currencyProvider);
    final now = ref.watch(clockProvider)();
    final theme = Theme.of(context);
    final start = monthStart(now), end = addMonths(now, 1);

    final spentBy = {for (final e in spendingByCategory(txs, start, end)) e.key: e.value};
    final totalLimit = budgets.fold(0.0, (s, b) => s + b.limit);
    final totalSpent = budgets.fold(0.0, (s, b) => s + (spentBy[b.category] ?? 0));
    final sorted = [...budgets]..sort((a, b) => categoryById(a.category).label.compareTo(categoryById(b.category).label));

    return Scaffold(
      appBar: AppBar(title: const Text('Budgets')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
        children: [
          if (budgets.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Monthly overview',
                      style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: money(totalSpent, currency),
                            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(
                            text: '  of ${money(totalLimit, currency)}',
                            style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    ProgressBar(
                      value: totalLimit == 0 ? 0 : totalSpent / totalLimit,
                      color: _statusColor(context, budgetStatus(totalSpent, totalLimit)),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      totalSpent < totalLimit
                          ? '${money(totalLimit - totalSpent, currency)} left for the next ${daysLeftInMonth(now)} days.'
                          : 'You have used all of this month\'s budget.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          SectionHeader('Categories', action: 'Add budget', onAction: () => _showBudgetSheet(context, ref)),
          if (budgets.isEmpty)
            EmptyState(
              icon: Icons.account_balance_wallet_outlined,
              title: 'No budgets yet',
              message: 'Set a monthly limit for a category, like food or transport, and see how much is left.',
              action: FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                onPressed: () => _showBudgetSheet(context, ref),
                child: const Text('Set a budget'),
              ),
            )
          else
            for (final b in sorted)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _BudgetTile(
                  budget: b,
                  spent: spentBy[b.category] ?? 0,
                  onTap: () => _showBudgetSheet(context, ref, existing: b),
                ),
              ),
          SectionHeader('Saving goals', action: 'Add goal', onAction: () => showGoalSheet(context)),
          if (goals.isEmpty)
            const EmptyState(
              icon: Icons.savings_outlined,
              title: 'No saving goals',
              message: 'Add a goal, like a new laptop, and track how close you are.',
            )
          else
            for (final g in goals)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    onTap: () => showGoalSheet(context, existing: g),
                    title: Text(g.name),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ProgressBar(value: g.progress, color: incomeColor(context)),
                          const SizedBox(height: 6),
                          Text('${money(g.saved, currency)} saved of ${money(g.target, currency)}'),
                        ],
                      ),
                    ),
                    trailing: Text('${(g.progress * 100).round()}%', style: theme.textTheme.titleMedium),
                  ),
                ),
              ),
        ],
      ),
    );
  }

  void _showBudgetSheet(BuildContext context, WidgetRef ref, {Budget? existing}) => showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _BudgetSheet(existing: existing),
  );
}

Color _statusColor(BuildContext context, BudgetStatus status) => switch (status) {
  BudgetStatus.safe => incomeColor(context),
  BudgetStatus.warning => AppColors.warning,
  BudgetStatus.reached => Theme.of(context).colorScheme.error,
};

class _BudgetTile extends ConsumerWidget {
  const _BudgetTile({required this.budget, required this.spent, required this.onTap});

  final Budget budget;
  final double spent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyProvider);
    final category = categoryById(budget.category);
    final status = budgetStatus(spent, budget.limit);
    final color = _statusColor(context, status);
    final theme = Theme.of(context);
    final label = switch (status) {
      BudgetStatus.safe => 'On track',
      BudgetStatus.warning => 'Almost there',
      BudgetStatus.reached => spent > budget.limit ? 'Over budget' : 'Limit reached',
    };
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  CategoryIcon(category, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(category.label, style: theme.textTheme.titleSmall),
                        Text(
                          label,
                          style: theme.textTheme.bodySmall?.copyWith(color: color, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(money(spent, currency), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                      Text('Limit ${money(budget.limit, currency)}', style: theme.textTheme.bodySmall),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ProgressBar(value: budget.limit == 0 ? 1 : spent / budget.limit, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class _BudgetSheet extends ConsumerStatefulWidget {
  const _BudgetSheet({this.existing});

  final Budget? existing;

  @override
  ConsumerState<_BudgetSheet> createState() => _BudgetSheetState();
}

class _BudgetSheetState extends ConsumerState<_BudgetSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _limit = TextEditingController(text: widget.existing?.limit.toStringAsFixed(0) ?? '');
  String? _category;

  @override
  void initState() {
    super.initState();
    _category = widget.existing?.category;
  }

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(budgetsProvider.notifier).save(Budget(category: _category!, limit: parseAmount(_limit.text)!));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(currencyProvider);
    final used = ref.watch(budgetsProvider).map((b) => b.category).toSet();
    final options = expenseCategories.where((c) => c.id == widget.existing?.category || !used.contains(c.id)).toList();
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.existing == null ? 'New monthly budget' : 'Edit budget', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            if (options.isEmpty)
              const Text('Every category already has a budget. Tap one to change it.')
            else ...[
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [
                  for (final c in options)
                    DropdownMenuItem(
                      value: c.id,
                      child: Row(
                        children: [
                          Icon(c.icon, color: c.color, size: 20),
                          const SizedBox(width: 10),
                          Text(c.label),
                        ],
                      ),
                    ),
                ],
                onChanged: widget.existing == null ? (v) => setState(() => _category = v) : null,
                validator: (v) => v == null ? 'Choose a category' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _limit,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'Monthly limit', prefixText: '${currency.symbol} '),
                validator: (v) {
                  final value = parseAmount(v ?? '');
                  if (value == null) return 'Enter an amount';
                  if (value <= 0) return 'Must be more than 0';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              FilledButton(onPressed: _save, child: const Text('Save budget')),
            ],
            if (widget.existing != null)
              TextButton(
                onPressed: () async {
                  await ref.read(budgetsProvider.notifier).remove(widget.existing!.category);
                  if (context.mounted) Navigator.pop(context);
                },
                child: Text('Delete budget', style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
          ],
        ),
      ),
    );
  }
}
