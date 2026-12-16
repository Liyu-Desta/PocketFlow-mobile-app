import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'screens/add_transaction_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/budgets_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'state/providers.dart';
import 'theme/app_theme.dart';

class PocketFlowApp extends ConsumerWidget {
  const PocketFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(settingsProvider.select((s) => s.themeMode));
    return MaterialApp(
      title: 'PocketFlow',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: mode,
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;

  static const _destinations = [
    (icon: Icons.home_outlined, selected: Icons.home, label: 'Home'),
    (icon: Icons.insights_outlined, selected: Icons.insights, label: 'Analytics'),
    (icon: Icons.account_balance_wallet_outlined, selected: Icons.account_balance_wallet, label: 'Budgets'),
    (icon: Icons.settings_outlined, selected: Icons.settings, label: 'Settings'),
  ];

  /// Screens wider than this (a tablet or a computer) get a side menu and
  /// wider pages instead of the phone layout.
  static const wideBreakpoint = 840.0;

  void _select(int i) => setState(() => _tab = i);

  Widget _pages({required bool wide}) {
    // Home uses the extra room for two columns; the other pages stay at a
    // comfortable reading width.
    Widget page(Widget child, double maxWidth) => Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
    return IndexedStack(
      index: _tab,
      children: [
        page(const HomeScreen(), wide ? 1100 : 560),
        page(const AnalyticsScreen(), wide ? 760 : 560),
        page(const BudgetsScreen(), wide ? 760 : 560),
        page(const SettingsScreen(), wide ? 760 : 560),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= wideBreakpoint) return _wideLayout(context, extended: width >= 1200);

    return Scaffold(
      body: _pages(wide: false),
      floatingActionButton: _tab == 3
          ? null
          : FloatingActionButton(
              tooltip: 'Add transaction',
              onPressed: () => openTransactionEditor(context),
              child: const Icon(Icons.add),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _select,
        destinations: [
          for (final d in _destinations)
            NavigationDestination(icon: Icon(d.icon), selectedIcon: Icon(d.selected), label: d.label),
        ],
      ),
    );
  }

  /// Tablet and computer layout: a menu on the left with the add button at
  /// the top, and the page next to it.
  Widget _wideLayout(BuildContext context, {required bool extended}) {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: extended,
            minExtendedWidth: 220,
            selectedIndex: _tab,
            onDestinationSelected: _select,
            labelType: extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
            leading: Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 20),
              child: extended
                  ? FloatingActionButton.extended(
                      tooltip: 'Add transaction',
                      elevation: 0,
                      onPressed: () => openTransactionEditor(context),
                      icon: const Icon(Icons.add),
                      label: const Text('Add transaction'),
                    )
                  : FloatingActionButton(
                      tooltip: 'Add transaction',
                      elevation: 0,
                      onPressed: () => openTransactionEditor(context),
                      child: const Icon(Icons.add),
                    ),
            ),
            destinations: [
              for (final d in _destinations)
                NavigationRailDestination(icon: Icon(d.icon), selectedIcon: Icon(d.selected), label: Text(d.label)),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(child: _pages(wide: true)),
        ],
      ),
    );
  }
}
