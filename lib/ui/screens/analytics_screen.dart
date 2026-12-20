import 'package:budget_buddy/core/theme/app_theme.dart';
import 'package:budget_buddy/core/utils/formatters.dart';
import 'package:budget_buddy/data/models/category_meta.dart';
import 'package:budget_buddy/state/budget_controller.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<BudgetController>();
    final s = c.strings;
    final expByCat = c.expenseByCategory;
    final totalExp = expByCat.values.fold(0, (a, b) => a + b);
    final totalInc = c.periodTransactions
        .where((t) => t.isIncome)
        .fold(0, (a, b) => a + b.amount);
    final savingsRate =
        totalInc > 0 ? (((totalInc - totalExp) / totalInc) * 100).round() : 0;
    final trend = c.sixMonthTrend;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          title: Text(s.analyticsTitle),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // KPI Strip
              Row(
                children: [
                  Expanded(
                    child: _KpiTile(
                      label: s.savingsRate,
                      value: '$savingsRate%',
                      valueColor:
                          savingsRate >= 0 ? AppTheme.emeraldDark : AppTheme.rose,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _KpiTile(
                      label: s.transactionCount,
                      value: '${c.periodTransactions.length}',
                      valueColor: AppTheme.indigo,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Expense Donut Chart Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.expenseByCategory,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        AppFormatters.formatPeriodLabel(
                          c.periodMode,
                          c.anchorDate,
                          isId: s.isId,
                        ),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color:
                                  Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 18),
                      if (expByCat.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 28),
                          child: Center(
                            child: Text(
                              s.noExpenseData,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        )
                      else ...[
                        SizedBox(
                          height: 200,
                          child: PieChart(
                            PieChartData(
                              centerSpaceRadius: 48,
                              sectionsSpace: 2,
                              sections: expByCat.entries.map((e) {
                                final meta = CategoryCatalog.byKey(e.key);
                                final pct = totalExp > 0
                                    ? (e.value / totalExp * 100)
                                    : 0.0;
                                return PieChartSectionData(
                                  color: meta.color,
                                  value: e.value.toDouble(),
                                  title: pct >= 9 ? '${pct.round()}%' : '',
                                  radius: 52,
                                  titleStyle: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        ...expByCat.entries.map((e) {
                          final meta = CategoryCatalog.byKey(e.key);
                          final pct = totalExp > 0
                              ? (e.value / totalExp * 100).toStringAsFixed(1)
                              : '0.0';
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: meta.color,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    s.categoryLabel(e.key),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  '$pct%',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  AppFormatters.rupiah(e.value),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 6-Month Bar Chart Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.cashflowTrend,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _LegendDot(color: AppTheme.emerald, label: s.income),
                          const SizedBox(width: 16),
                          _LegendDot(color: AppTheme.rose, label: s.expense),
                        ],
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 210,
                        child: BarChart(
                          BarChartData(
                            gridData: const FlGridData(show: true, drawVerticalLine: false),
                            borderData: FlBorderData(show: false),
                            titlesData: FlTitlesData(
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 48,
                                  getTitlesWidget: (val, _) => Text(
                                    AppFormatters.compactRupiah(
                                      val.round(),
                                      isId: s.isId,
                                    ),
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                ),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (val, _) {
                                    final idx = val.toInt();
                                    if (idx < 0 || idx >= trend.length) {
                                      return const SizedBox.shrink();
                                    }
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(
                                        AppFormatters.shortMonth(
                                          trend[idx].month,
                                          isId: s.isId,
                                        ),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            barGroups: List.generate(trend.length, (i) {
                              final pt = trend[i];
                              return BarChartGroupData(
                                x: i,
                                barsSpace: 4,
                                barRods: [
                                  BarChartRodData(
                                    toY: pt.income.toDouble(),
                                    color: AppTheme.emerald,
                                    width: 10,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(4),
                                    ),
                                  ),
                                  BarChartRodData(
                                    toY: pt.expense.toDouble(),
                                    color: AppTheme.rose,
                                    width: 10,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(4),
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _KpiTile({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: valueColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
