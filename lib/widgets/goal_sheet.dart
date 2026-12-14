import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/savings_goal.dart';
import '../state/providers.dart';
import '../utils/format.dart';

Future<void> showGoalSheet(BuildContext context, {SavingsGoal? existing}) => showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _GoalSheet(existing: existing),
);

class _GoalSheet extends ConsumerStatefulWidget {
  const _GoalSheet({this.existing});

  final SavingsGoal? existing;

  @override
  ConsumerState<_GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends ConsumerState<_GoalSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late final _target = TextEditingController(text: widget.existing == null ? '' : widget.existing!.target.toStringAsFixed(0));
  late final _saved = TextEditingController(text: widget.existing == null ? '0' : widget.existing!.saved.toStringAsFixed(0));

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    _saved.dispose();
    super.dispose();
  }

  String? _amount(String? v, {bool allowZero = false}) {
    final value = parseAmount(v ?? '');
    if (value == null) return 'Enter an amount';
    if (value < 0 || (!allowZero && value == 0)) return allowZero ? 'Cannot be negative' : 'Must be more than 0';
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final goal = SavingsGoal(
      id: widget.existing?.id ?? newId(),
      name: _name.text.trim(),
      target: parseAmount(_target.text)!,
      saved: parseAmount(_saved.text)!,
    );
    await ref.read(goalsProvider.notifier).save(goal);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(currencyProvider);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.existing == null ? 'New saving goal' : 'Edit saving goal', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              maxLength: 40,
              decoration: const InputDecoration(labelText: 'What are you saving for?', counterText: ''),
              validator: (v) => (v ?? '').trim().isEmpty ? 'Enter a name' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _target,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: 'Target amount', prefixText: '${currency.symbol} '),
              validator: _amount,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _saved,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: 'Saved so far', prefixText: '${currency.symbol} '),
              validator: (v) => _amount(v, allowZero: true),
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: _save, child: const Text('Save goal')),
            if (widget.existing != null)
              TextButton(
                onPressed: () async {
                  await ref.read(goalsProvider.notifier).remove(widget.existing!.id);
                  if (context.mounted) Navigator.pop(context);
                },
                child: Text('Delete goal', style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
          ],
        ),
      ),
    );
  }
}
