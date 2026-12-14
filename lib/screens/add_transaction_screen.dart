import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/category.dart';
import '../models/transaction.dart';
import '../state/providers.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

Future<void> openTransactionEditor(BuildContext context, {Transaction? existing}) => Navigator.of(
  context,
).push(MaterialPageRoute(fullscreenDialog: true, builder: (_) => AddTransactionScreen(existing: existing)));

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key, this.existing});

  final Transaction? existing;

  @override
  ConsumerState<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _title;
  late final TextEditingController _note;
  late TxType _type;
  late String _category;
  late DateTime _date;

  bool get _editing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _amount = TextEditingController(text: e == null ? '' : _plain(e.amount));
    _title = TextEditingController(text: e?.title ?? '');
    _note = TextEditingController(text: e?.note ?? '');
    _type = e?.type ?? TxType.expense;
    _category = e?.category ?? expenseCategories.first.id;
    _date = e?.date ?? ref.read(clockProvider)();
  }

  static String _plain(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  @override
  void dispose() {
    _amount.dispose();
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  List<Category> get _categories => _type == TxType.expense ? expenseCategories : incomeCategories;

  void _setType(TxType type) {
    if (type == _type) return;
    setState(() {
      _type = type;
      _category = _categories.first.id;
    });
  }

  Future<void> _pickDate() async {
    final now = ref.read(clockProvider)();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (picked != null) {
      setState(() => _date = DateTime(picked.year, picked.month, picked.day, _date.hour, _date.minute));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final tx = Transaction(
      id: widget.existing?.id ?? newId(),
      title: _title.text.trim(),
      amount: parseAmount(_amount.text)!,
      type: _type,
      category: _category,
      date: _date,
      note: _note.text.trim(),
    );
    await ref.read(transactionsProvider.notifier).save(tx);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final ok = await confirm(context, title: 'Delete transaction?', message: 'This cannot be undone.', action: 'Delete');
    if (!ok) return;
    await ref.read(transactionsProvider.notifier).remove(widget.existing!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = ref.watch(currencyProvider);
    final accent = _type == TxType.expense ? theme.colorScheme.error : incomeColor(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? 'Edit transaction' : 'Add transaction'),
        actions: [if (_editing) IconButton(tooltip: 'Delete', icon: const Icon(Icons.delete_outline), onPressed: _delete)],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                Text('Amount', style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),
                TextFormField(
                  key: const Key('amountField'),
                  controller: _amount,
                  autofocus: !_editing,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                  style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700, color: accent),
                  decoration: InputDecoration(prefixText: '${currency.symbol} ', hintText: '0.00'),
                  validator: (v) {
                    final value = parseAmount(v ?? '');
                    if (value == null) return 'Enter an amount';
                    if (value <= 0) return 'The amount must be more than 0';
                    if (value > 1e12) return 'That amount is too large';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                SegmentedButton<TxType>(
                  segments: const [
                    ButtonSegment(value: TxType.expense, label: Text('Expense'), icon: Icon(Icons.arrow_outward)),
                    ButtonSegment(value: TxType.income, label: Text('Income'), icon: Icon(Icons.call_received)),
                  ],
                  selected: {_type},
                  onSelectionChanged: (s) => _setType(s.first),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  key: const Key('titleField'),
                  controller: _title,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: 60,
                  decoration: const InputDecoration(labelText: 'Description', prefixIcon: Icon(Icons.edit_note), counterText: ''),
                ),
                SectionHeader('Category'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in _categories)
                      ChoiceChip(
                        showCheckmark: false,
                        avatar: Icon(c.icon, size: 18, color: c.color),
                        label: Text(c.label),
                        selected: _category == c.id,
                        onSelected: (_) => setState(() => _category = c.id),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                ListTile(
                  tileColor: theme.colorScheme.surfaceContainerLow,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  leading: const Icon(Icons.calendar_today_outlined),
                  title: const Text('Date'),
                  subtitle: Text(DateFormat('EEE, MMM d, y').format(_date)),
                  onTap: _pickDate,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _note,
                  maxLines: 3,
                  maxLength: 300,
                  decoration: const InputDecoration(labelText: 'Note (optional)', alignLabelWithHint: true),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: FilledButton.icon(
                key: const Key('saveButton'),
                onPressed: _save,
                icon: const Icon(Icons.check_circle_outline),
                label: Text(_editing ? 'Save changes' : 'Save transaction'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
