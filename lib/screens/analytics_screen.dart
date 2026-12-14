import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../logic/finance.dart';
import '../models/category.dart';
import '../state/providers.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  Period _period = Period.thisMonth;

  @override
  Widget build(BuildContext context) {
    final txs = ref.watch(transactionsProvider);
    final currency = ref.watch(currencyProvider);
    final now = ref.watch(clockProvider)();
    final theme = Theme.of(context);

    final (start, end) = _period.range(now);
    final (prevStart, prevEnd) = _period.previousRange(now);
    final spent = totalsBetween(txs, start, end).expense;
    final change = percentChange(spent, totalsBetween(txs, prevStart, prevEnd).expense);
    final byCategory = spendingByCategory(txs, start, end);
    final months = recentMonths(txs, now, 6);

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in Period.values)
                ChoiceChip(
                  showCheckmark: false,
                  label: Text(p.label),
                  selected: p == _period,
                  onSelected: (_) => setState(() => _period = p),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total spending', style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 6),
                  Text(money(spent, currency), style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                  if (change != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          change <= 0 ? Icons.trending_down : Icons.trending_up,
                          size: 18,
                          color: change <= 0 ? incomeColor(context) : theme.colorScheme.error,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '${change.abs().round()}% ${change <= 0 ? 'less' : 'more'} than the period before',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SectionHeader('Spending by category'),
          if (byCategory.isEmpty)
            const EmptyState(
              icon: Icons.pie_chart_outline,
              title: 'No spending in this period',
              message: 'Expenses you add will appear here.',
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    SizedBox(
                      height: 200,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 56,
                          sections: [
                            for (final e in byCategory)
                              PieChartSectionData(
                                value: e.value,
                                color: categoryById(e.key).color,
                                radius: 34,
                                title: spent == 0 || e.value / spent < 0.08 ? '' : '${(e.value / spent * 100).round()}%',
                                titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (final e in byCategory)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            CategoryIcon(categoryById(e.key), size: 36),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(categoryById(e.key).label, style: theme.textTheme.titleSmall),
                                  Text(_count(countInCategory(txs, e.key, start, end)), style: theme.textTheme.bodySmall),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  money(e.value, currency),
                                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                                ),
                                Text('${(e.value / spent * 100).toStringAsFixed(0)}%', style: theme.textTheme.bodySmall),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          const SectionHeader('Income vs expenses, last 6 months'),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 20, 20, 12),
              child: Column(
                children: [
                  SizedBox(height: 200, child: _IncomeExpenseChart(months: months)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _Legend(color: incomeColor(context), label: 'Income'),
                      const SizedBox(width: 20),
                      _Legend(color: theme.colorScheme.error, label: 'Expenses'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IncomeExpenseChart extends ConsumerWidget {
  const _IncomeExpenseChart({required this.months});

  final List<MonthSummary> months;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currency = ref.watch(currencyProvider);
    final top = months.fold(0.0, (m, s) => math.max(m, math.max(s.totals.income, s.totals.expense)));
    final maxY = top == 0 ? 1.0 : top * 1.15;
    return BarChart(
      BarChartData(
        maxY: maxY,
        alignment: BarChartAlignment.spaceAround,
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: maxY / 4,
          getDrawingHorizontalLine: (_) => FlLine(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5), strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, _, rod, rodIndex) => BarTooltipItem(
              '${rodIndex == 0 ? 'Income' : 'Expenses'}\n${money(rod.toY, currency)}',
              const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              interval: maxY / 4,
              getTitlesWidget: (v, meta) => v == meta.max
                  ? const SizedBox.shrink()
                  : Text(NumberFormat.compact().format(v), style: theme.textTheme.labelSmall),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, meta) => Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(DateFormat('MMM').format(months[v.toInt()].month), style: theme.textTheme.labelSmall),
              ),
            ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < months.length; i++)
            BarChartGroupData(
              x: i,
              barsSpace: 4,
              barRods: [
                BarChartRodData(
                  toY: months[i].totals.income,
                  color: incomeColor(context),
                  width: 10,
                  borderRadius: BorderRadius.circular(4),
                ),
                BarChartRodData(
                  toY: months[i].totals.expense,
                  color: theme.colorScheme.error,
                  width: 10,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

String _count(int n) => n == 1 ? '1 transaction' : '$n transactions';
