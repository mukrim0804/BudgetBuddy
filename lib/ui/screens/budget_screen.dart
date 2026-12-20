import 'package:budget_buddy/core/theme/app_theme.dart';
import 'package:budget_buddy/core/utils/formatters.dart';
import 'package:budget_buddy/data/models/category_meta.dart';
import 'package:budget_buddy/state/budget_controller.dart';
import 'package:budget_buddy/ui/widgets/transaction_form_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  Future<void> _showLimitDialog(
    BuildContext context,
    BudgetController c,
    BudgetProgress item,
  ) {
    return showDialog<void>(
      context: context,
      builder: (_) => _BudgetLimitDialog(controller: c, item: item),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<BudgetController>();
    final s = c.strings;
    final keys = CategoryCatalog.expenseCategories.map((e) => e.key).toList();
    final items = c.monthlyBudgetProgress(keys);

    final totalSpent = items.fold(0, (sum, i) => sum + i.spent);
    final totalLimit = items.fold(0, (sum, i) => sum + (i.limit ?? 0));

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          title: Text(s.budgetsTitle),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Monthly Summary Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${s.budgetSummary} (${AppFormatters.formatPeriodLabel(PeriodMode.monthly, c.anchorDate, isId: s.isId)})',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color:
                                  Theme.of(context).colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            AppFormatters.rupiah(totalSpent),
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          if (totalLimit > 0)
                            Text(
                              '/ ${AppFormatters.rupiah(totalLimit)}',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                        ],
                      ),
                      if (totalLimit > 0) ...[
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: (totalSpent / totalLimit).clamp(0.0, 1.0),
                            minHeight: 8,
                            color: totalSpent > totalLimit
                                ? AppTheme.rose
                                : (totalSpent / totalLimit) >= 0.75
                                    ? AppTheme.amber
                                    : AppTheme.emerald,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Per-category budget cards
              ...items.map((item) {
                final meta = CategoryCatalog.byKey(item.category);
                final Color statusColor = item.limit == null
                    ? AppTheme.slate400
                    : item.isOverBudget
                        ? AppTheme.rose
                        : item.isNearLimit
                            ? AppTheme.amber
                            : AppTheme.emerald;
                final String statusLabel = item.limit == null
                    ? s.noLimitSet
                    : item.isOverBudget
                        ? s.overBudget
                        : item.isNearLimit
                            ? s.nearLimit
                            : s.onTrack;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: InkWell(
                      onTap: () => _showLimitDialog(context, c, item),
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: meta.color.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(meta.icon, color: meta.color, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        s.categoryLabel(item.category),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item.limit != null
                                            ? '${AppFormatters.rupiah(item.spent)} / ${AppFormatters.rupiah(item.limit!)}'
                                            : AppFormatters.rupiah(item.spent),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    statusLabel,
                                    style: TextStyle(
                                      color: statusColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (item.limit != null) ...[
                              const SizedBox(height: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: item.ratio.clamp(0.0, 1.0),
                                  minHeight: 7,
                                  color: statusColor,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${(item.ratio * 100).round()}%',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: statusColor,
                                    ),
                                  ),
                                  Text(
                                    item.isOverBudget
                                        ? '${s.exceededBy} ${AppFormatters.rupiah(item.spent - item.limit!)}'
                                        : '${s.remaining} ${AppFormatters.rupiah(item.limit! - item.spent)}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ]),
          ),
        ),
      ],
    );
  }
}

class _BudgetLimitDialog extends StatefulWidget {
  final BudgetController controller;
  final BudgetProgress item;

  const _BudgetLimitDialog({
    required this.controller,
    required this.item,
  });

  @override
  State<_BudgetLimitDialog> createState() => _BudgetLimitDialogState();
}

class _BudgetLimitDialogState extends State<_BudgetLimitDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(
      text: widget.item.limit != null
          ? NumberFormat.decimalPattern('id_ID').format(widget.item.limit)
          : '',
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.controller.strings;
    final item = widget.item;

    return AlertDialog(
      title: Text('${s.setBudgetLimit} — ${s.categoryLabel(item.category)}'),
      content: TextField(
        controller: _ctrl,
        keyboardType: TextInputType.number,
        autofocus: true,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          ThousandsSeparatorInputFormatter(),
        ],
        decoration: InputDecoration(
          labelText: s.monthlyLimit,
          prefixText: 'Rp ',
        ),
      ),
      actions: [
        if (item.limit != null)
          TextButton(
            onPressed: () async {
              await widget.controller.removeBudgetLimit(item.category);
              if (context.mounted) Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.rose),
            child: Text(s.removeBudget),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: () async {
            final digits = _ctrl.text.replaceAll(RegExp(r'[^0-9]'), '');
            final amount = int.tryParse(digits) ?? 0;
            if (amount > 0) {
              await widget.controller.setBudgetLimit(item.category, amount);
              if (context.mounted) Navigator.of(context).pop();
            }
          },
          child: Text(s.save),
        ),
      ],
    );
  }
}
