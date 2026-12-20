import 'package:budget_buddy/data/models/category_meta.dart';
import 'package:budget_buddy/data/models/transaction_model.dart';
import 'package:budget_buddy/state/budget_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class FilterSortSheet extends StatefulWidget {
  const FilterSortSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const FilterSortSheet(),
    );
  }

  @override
  State<FilterSortSheet> createState() => _FilterSortSheetState();
}

class _FilterSortSheetState extends State<FilterSortSheet> {
  String? _selectedCategory;
  TransactionType? _selectedType;
  late SortOrder _selectedSort;

  @override
  void initState() {
    super.initState();
    final c = context.read<BudgetController>();
    _selectedCategory = c.categoryFilter;
    _selectedType = c.typeFilter;
    _selectedSort = c.sortOrder;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<BudgetController>();
    final s = c.strings;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  s.filterAndSort,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                TextButton(
                  onPressed: () {
                    c.resetFilters();
                    Navigator.of(context).pop();
                  },
                  child: Text(s.resetFilter),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Type Filter
            Text(
              s.transactionType,
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: Text(s.all),
                  selected: _selectedType == null,
                  onSelected: (_) => setState(() => _selectedType = null),
                ),
                ChoiceChip(
                  label: Text(s.income),
                  selected: _selectedType == TransactionType.income,
                  onSelected: (_) =>
                      setState(() => _selectedType = TransactionType.income),
                ),
                ChoiceChip(
                  label: Text(s.expense),
                  selected: _selectedType == TransactionType.expense,
                  onSelected: (_) =>
                      setState(() => _selectedType = TransactionType.expense),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Category Filter
            Text(
              s.category,
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: Text(s.all),
                  selected: _selectedCategory == null,
                  onSelected: (_) => setState(() => _selectedCategory = null),
                ),
                ...CategoryCatalog.all.map(
                  (cat) => ChoiceChip(
                    label: Text(s.categoryLabel(cat.key)),
                    selected: _selectedCategory == cat.key,
                    onSelected: (_) =>
                        setState(() => _selectedCategory = cat.key),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Sort Order
            Text(
              s.sortBy,
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: Text(s.sortNewest),
                  selected: _selectedSort == SortOrder.newest,
                  onSelected: (_) =>
                      setState(() => _selectedSort = SortOrder.newest),
                ),
                ChoiceChip(
                  label: Text(s.sortOldest),
                  selected: _selectedSort == SortOrder.oldest,
                  onSelected: (_) =>
                      setState(() => _selectedSort = SortOrder.oldest),
                ),
                ChoiceChip(
                  label: Text(s.sortHighest),
                  selected: _selectedSort == SortOrder.highest,
                  onSelected: (_) =>
                      setState(() => _selectedSort = SortOrder.highest),
                ),
                ChoiceChip(
                  label: Text(s.sortLowest),
                  selected: _selectedSort == SortOrder.lowest,
                  onSelected: (_) =>
                      setState(() => _selectedSort = SortOrder.lowest),
                ),
              ],
            ),
            const SizedBox(height: 20),

            FilledButton(
              onPressed: () {
                c.setFilters(
                  category: _selectedCategory,
                  type: _selectedType,
                  sortOrder: _selectedSort,
                );
                Navigator.of(context).pop();
              },
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                s.apply,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
