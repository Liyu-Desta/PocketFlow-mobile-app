import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../logic/csv_export.dart';
import '../models/app_settings.dart';
import '../state/providers.dart';
import '../utils/file_saver.dart';
import '../widgets/common.dart';

const appVersion = '1.1.1';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final currency = ref.watch(currencyProvider);
    final theme = Theme.of(context);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        children: [
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.12),
                child: Text(
                  settings.name.isEmpty ? '?' : settings.name[0].toUpperCase(),
                  style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w600),
                ),
              ),
              title: Text(settings.name.isEmpty ? 'Add your name' : settings.name),
              subtitle: const Text('Used only for the greeting on Home'),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () => _editName(context, ref, settings.name),
            ),
          ),
          const SectionHeader('Preferences'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Theme'),
                  trailing: DropdownButton<ThemeMode>(
                    value: settings.themeMode,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
                      DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
                      DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
                    ],
                    onChanged: (m) => m == null ? null : notifier.setThemeMode(m),
                  ),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.payments_outlined),
                  title: const Text('Currency'),
                  subtitle: Text('${currency.code} - ${currency.name}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _pickCurrency(context, ref, settings.currency),
                ),
              ],
            ),
          ),
          const SectionHeader('Data'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.ios_share),
                  title: const Text('Export transactions'),
                  subtitle: const Text('Save as a CSV file for Excel or Google Sheets'),
                  onTap: () => _export(context, ref),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.auto_awesome_outlined),
                  title: const Text('Load example data'),
                  subtitle: const Text('Replaces your data with 6 months of examples'),
                  onTap: () async {
                    final ok = await confirm(
                      context,
                      title: 'Load example data?',
                      message: 'This replaces your transactions, budgets and goals with example data.',
                      action: 'Load',
                    );
                    if (ok) await ref.read(dataActionsProvider).loadSampleData();
                  },
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: Icon(Icons.delete_forever_outlined, color: theme.colorScheme.error),
                  title: Text('Clear all data', style: TextStyle(color: theme.colorScheme.error)),
                  subtitle: const Text('Deletes all transactions, budgets and goals'),
                  onTap: () async {
                    final ok = await confirm(
                      context,
                      title: 'Clear all data?',
                      message: 'All transactions, budgets and goals on this device will be deleted. This cannot be undone.',
                      action: 'Delete everything',
                    );
                    if (ok) await ref.read(dataActionsProvider).clearAll();
                  },
                ),
              ],
            ),
          ),
          const SectionHeader('About'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('PocketFlow $appVersion', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 6),
                  Text(
                    'Your data stays on this device. PocketFlow has no account, no server and no tracking.',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editName(BuildContext context, WidgetRef ref, String current) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _NameDialog(initial: current),
    );
    if (name != null) await ref.read(settingsProvider.notifier).setName(name);
  }

  Future<void> _pickCurrency(BuildContext context, WidgetRef ref, String current) async {
    final code = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final c in currencies)
              RadioListTile<String>(
                value: c.code,
                groupValue: current,
                onChanged: (v) => Navigator.pop(context, v),
                title: Text(c.name),
                subtitle: Text('${c.code} (${c.symbol})'),
              ),
          ],
        ),
      ),
    );
    if (code != null) await ref.read(settingsProvider.notifier).setCurrency(code);
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final txs = ref.read(transactionsProvider);
    final messenger = ScaffoldMessenger.of(context);
    if (txs.isEmpty) {
      messenger.showSnackBar(const SnackBar(content: Text('There are no transactions to export yet.')));
      return;
    }
    final csv = transactionsToCsv(txs, ref.read(currencyProvider).code);
    final name = 'pocketflow-${DateFormat('yyyy-MM-dd').format(DateTime.now())}.csv';
    try {
      await saveTextFile(name, csv, 'text/csv');
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Could not export the file. Please try again.')));
    }
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initial});

  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Your name'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 30,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(hintText: 'First name'),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(context, _controller.text), child: const Text('Save')),
      ],
    );
  }
}
