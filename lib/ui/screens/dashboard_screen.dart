import 'package:budget_buddy/core/theme/app_theme.dart';
import 'package:budget_buddy/core/utils/formatters.dart';
import 'package:budget_buddy/data/models/category_meta.dart';
import 'package:budget_buddy/data/models/transaction_model.dart';
import 'package:budget_buddy/state/budget_controller.dart';
import 'package:budget_buddy/ui/widgets/filter_sort_sheet.dart';
import 'package:budget_buddy/ui/widgets/transaction_form_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAnchorDate(BudgetController c) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: c.anchorDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      c.setAnchorDate(picked);
    }
  }

  Future<void> _deleteWithUndo(
    BudgetController c,
    TransactionEntry tx,
  ) async {
    final s = c.strings;
    await c.deleteTransaction(tx.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(s.deletedMessage),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: s.undo,
            onPressed: () => c.restoreTransaction(tx),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<BudgetController>();
    final s = c.strings;
    final txs = c.visibleTransactions;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          title: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppTheme.slate900,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.appTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  Text(
                    c.displayName,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: s.filterAndSort,
              onPressed: () => FilterSortSheet.show(context),
              icon: Badge(
                isLabelVisible: c.hasActiveFilters,
                child: const Icon(Icons.tune_rounded),
              ),
            ),
            const SizedBox(width: 4),
          ],
        ),

        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Net Balance Hero Card
              _BalanceCard(
                netBalance: c.netBalance,
                income: c.totalIncome,
                expense: c.totalExpense,
                netLabel: s.netBalance,
                incomeLabel: s.income,
                expenseLabel: s.expense,
              ),
              const SizedBox(height: 16),

              // Period Mode Switcher (Daily / Weekly / Monthly / Yearly)
              SegmentedButton<PeriodMode>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: PeriodMode.daily, label: Text(s.periodDaily)),
                  ButtonSegment(value: PeriodMode.weekly, label: Text(s.periodWeekly)),
                  ButtonSegment(value: PeriodMode.monthly, label: Text(s.periodMonthly)),
                  ButtonSegment(value: PeriodMode.yearly, label: Text(s.periodYearly)),
                ],
                selected: {c.periodMode},
                onSelectionChanged: (set) => c.setPeriodMode(set.first),
              ),
              const SizedBox(height: 10),

              // Date Navigator Bar
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => c.shiftPeriod(-1),
                        icon: const Icon(Icons.chevron_left_rounded),
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () => _pickAnchorDate(c),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.calendar_month_rounded, size: 16),
                                const SizedBox(width: 6),
                                Text(
                                  AppFormatters.formatPeriodLabel(
                                    c.periodMode,
                                    c.anchorDate,
                                    isId: s.isId,
                                  ),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => c.shiftPeriod(1),
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Search Bar
              TextField(
                controller: _searchCtrl,
                onChanged: c.setSearchQuery,
                decoration: InputDecoration(
                  hintText: s.searchHint,
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: c.searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _searchCtrl.clear();
                            c.setSearchQuery('');
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 14),

              // Active Filter Chips
              if (c.categoryFilter != null || c.typeFilter != null) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (c.typeFilter != null)
                      InputChip(
                        label: Text(
                          c.typeFilter == TransactionType.income
                              ? s.income
                              : s.expense,
                        ),
                        onDeleted: () => c.setFilters(
                          category: c.categoryFilter,
                          type: null,
                        ),
                      ),
                    if (c.categoryFilter != null)
                      InputChip(
                        label: Text(s.categoryLabel(c.categoryFilter!)),
                        onDeleted: () => c.setFilters(
                          category: null,
                          type: c.typeFilter,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
              ],

              // Transaction List or Empty State
              if (txs.isEmpty)
                _EmptyState(
                  title: s.emptyTransactionsTitle,
                  subtitle: s.emptyTransactionsSubtitle,
                  demoButtonLabel: s.loadDemoQuick,
                  showDemoButton: c.allTransactions.isEmpty,
                  onLoadDemo: () => c.loadDemoData(),
                )
              else
                ...txs.map(
                  (tx) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Dismissible(
                      key: ValueKey(tx.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: AppTheme.rose,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                      ),
                      onDismissed: (_) => _deleteWithUndo(c, tx),
                      child: _TransactionTile(
                        entry: tx,
                        categoryLabel: s.categoryLabel(tx.category),
                        isId: s.isId,
                        onTap: () => TransactionFormSheet.show(context, existing: tx),
                      ),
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

class _BalanceCard extends StatelessWidget {
  final int netBalance;
  final int income;
  final int expense;
  final String netLabel;
  final String incomeLabel;
  final String expenseLabel;

  const _BalanceCard({
    required this.netBalance,
    required this.income,
    required this.expense,
    required this.netLabel,
    required this.incomeLabel,
    required this.expenseLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.slate900, Color(0xFF1E293B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.slate900.withValues(alpha: 0.16),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            netLabel,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            AppFormatters.rupiah(netBalance),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _MiniFlowStat(
                  icon: Icons.arrow_downward_rounded,
                  iconColor: AppTheme.emerald,
                  label: incomeLabel,
                  value: AppFormatters.rupiah(income),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniFlowStat(
                  icon: Icons.arrow_upward_rounded,
                  iconColor: const Color(0xFFFB7185),
                  label: expenseLabel,
                  value: AppFormatters.rupiah(expense),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniFlowStat extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _MiniFlowStat({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final TransactionEntry entry;
  final String categoryLabel;
  final bool isId;
  final VoidCallback onTap;

  const _TransactionTile({
    required this.entry,
    required this.categoryLabel,
    required this.isId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final meta = CategoryCatalog.byKey(entry.category);
    final amountColor = entry.isIncome ? AppTheme.emeraldDark : AppTheme.rose;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: meta.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(meta.icon, color: meta.color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      categoryLabel,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry.note.isNotEmpty
                          ? '${entry.note} · ${AppFormatters.formatDate(entry.date, isId: isId)}'
                          : AppFormatters.formatDate(entry.date, isId: isId),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                AppFormatters.rupiah(
                  entry.isIncome ? entry.amount : -entry.amount,
                  withSign: true,
                ),
                style: TextStyle(
                  color: amountColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 14.5,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final String demoButtonLabel;
  final bool showDemoButton;
  final VoidCallback onLoadDemo;

  const _EmptyState({
    required this.title,
    required this.subtitle,
    required this.demoButtonLabel,
    required this.showDemoButton,
    required this.onLoadDemo,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
        child: Column(
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            if (showDemoButton) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: onLoadDemo,
                icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                label: Text(demoButtonLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
