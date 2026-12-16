import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logic/finance.dart';
import '../models/savings_goal.dart';
import '../state/providers.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/goal_sheet.dart';
import 'transactions_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txs = ref.watch(transactionsProvider);
    final goals = ref.watch(goalsProvider);
    final name = ref.watch(settingsProvider.select((s) => s.name));
    final currency = ref.watch(currencyProvider);
    final now = ref.watch(clockProvider)();
    final total = ref.watch(totalBalanceProvider);
    final month = monthTotals(txs, now);
    final change = weeklySpendingChange(txs, now);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.asset('assets/logo.png', width: 32, height: 32)),
            const SizedBox(width: 10),
            const Text('PocketFlow'),
          ],
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final header = [
            Text(
              'WELCOME BACK',
              style: theme.textTheme.labelMedium?.copyWith(letterSpacing: 1.2, color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 4),
            Text(
              name.isEmpty ? greeting(now) : '${greeting(now)}, $name',
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 20),
          ];
          final summary = [
            _BalanceCard(
              currencyLabel: currency.code,
              text: money(total, currency),
              showHint: total == 0 && txs.isEmpty,
              onEdit: () => _editBalance(context, ref, total),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Income this month',
                    value: money(month.income, currency),
                    icon: Icons.trending_up,
                    color: incomeColor(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: 'Spent this month',
                    value: money(month.expense, currency),
                    icon: Icons.trending_down,
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _GoalCard(goals: goals),
          ];
          final weekly = [
            if (change != null) ...[const SizedBox(height: 14), _WeeklyCard(change: change)],
          ];
          // On a wide screen, recent transactions sit next to the balance, so
          // there is room to show more of them.
          final wide = constraints.maxWidth >= 760;
          final recent = [
            SectionHeader(
              'Recent transactions',
              action: txs.isEmpty ? null : 'View all',
              onAction: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TransactionsScreen())),
            ),
            if (txs.isEmpty)
              EmptyState(
                icon: Icons.receipt_long,
                title: 'No transactions yet',
                message: 'Tap + to add your first income or expense, or load example data to look around.',
                action: OutlinedButton(
                  onPressed: () => ref.read(dataActionsProvider).loadSampleData(),
                  child: const Text('Load example data'),
                ),
              )
            else
              for (final t in txs.take(wide ? 8 : 5))
                Padding(padding: const EdgeInsets.only(bottom: 10), child: TransactionTile(t)),
          ];

          if (!wide) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
              children: [...header, ...summary, ...recent, ...weekly],
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(32, 8, 32, 40),
            children: [
              ...header,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [...summary, ...weekly]),
                  ),
                  const SizedBox(width: 28),
                  Expanded(
                    // Lines the list up with the top of the balance card.
                    child: Transform.translate(
                      offset: const Offset(0, -24),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: recent),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _editBalance(BuildContext context, WidgetRef ref, double current) async {
    final amount = await showDialog<double>(
      context: context,
      builder: (_) => _BalanceDialog(initial: current),
    );
    if (amount != null) await ref.read(dataActionsProvider).setBalance(amount);
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.currencyLabel, required this.text, required this.showHint, required this.onEdit});

  final String currencyLabel;
  final String text;
  final bool showHint;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryContainer],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.25), blurRadius: 18, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.account_balance_wallet_outlined, color: Colors.white),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(20)),
                child: Text(currencyLabel, style: const TextStyle(color: Colors.white)),
              ),
              const SizedBox(width: 4),
              IconButton(
                key: const Key('editBalance'),
                tooltip: 'Set your balance',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 26),
          Text('Total balance', style: TextStyle(color: Colors.white.withValues(alpha: 0.8))),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              text,
              style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w700),
            ),
          ),
          if (showHint) ...[
            const SizedBox(height: 6),
            Text(
              'Tap the pencil to enter the money you have now.',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }
}

class _BalanceDialog extends StatefulWidget {
  const _BalanceDialog({required this.initial});

  final double initial;

  @override
  State<_BalanceDialog> createState() => _BalanceDialogState();
}

class _BalanceDialogState extends State<_BalanceDialog> {
  late final _controller = TextEditingController(
    text: widget.initial == 0 ? '' : widget.initial.toStringAsFixed(2).replaceAll(RegExp(r'\.00$'), ''),
  );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final value = parseAmount(_controller.text.isEmpty ? '0' : _controller.text);
    if (value == null) {
      setState(() => _error = 'Enter a number, for example 5000');
      return;
    }
    Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Your balance'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('How much money do you have now? Your income and spending will be added to this.'),
          const SizedBox(height: 12),
          TextField(
            key: const Key('balanceField'),
            controller: _controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,-]'))],
            decoration: InputDecoration(hintText: '0.00', errorText: _error),
            onSubmitted: (_) => _save(),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(key: const Key('saveBalance'), onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.icon, required this.color});

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 10),
            Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalCard extends ConsumerWidget {
  const _GoalCard({required this.goals});

  final List<SavingsGoal> goals;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currency = ref.watch(currencyProvider);
    if (goals.isEmpty) {
      return Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: Icon(Icons.savings_outlined, color: theme.colorScheme.primary),
          title: const Text('Set a saving goal'),
          subtitle: const Text('Track money you put aside for something'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => showGoalSheet(context),
        ),
      );
    }
    final goal = goals.first;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => showGoalSheet(context, existing: goal),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.savings_outlined, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('Saving goal: ${goal.name}', style: theme.textTheme.titleSmall, overflow: TextOverflow.ellipsis),
                  ),
                  Text(
                    '${(goal.progress * 100).round()}%',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ProgressBar(value: goal.progress, color: theme.colorScheme.primary),
              const SizedBox(height: 8),
              Text(
                '${money(goal.saved, currency)} of ${money(goal.target, currency)}',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeeklyCard extends StatelessWidget {
  const _WeeklyCard({required this.change});

  final double change;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final less = change <= 0;
    final pct = change.abs().round();
    return Card(
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(
              less ? Icons.rocket_launch_outlined : Icons.info_outline,
              color: less ? incomeColor(context) : AppColors.warning,
              size: 32,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(less ? 'Nice work this week' : 'Spending is up this week', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(
                    less
                        ? 'You spent $pct% less in the last 7 days than the 7 days before.'
                        : 'You spent $pct% more in the last 7 days than the 7 days before.',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
