import 'package:budget_buddy/core/theme/app_theme.dart';
import 'package:budget_buddy/core/utils/formatters.dart';
import 'package:budget_buddy/data/models/category_meta.dart';
import 'package:budget_buddy/data/models/transaction_model.dart';
import 'package:budget_buddy/state/budget_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  static final NumberFormat _fmt = NumberFormat.decimalPattern('id_ID');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(text: '');
    }
    final parsed = int.tryParse(digits);
    if (parsed == null) return oldValue;
    final formatted = _fmt.format(parsed);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class TransactionFormSheet extends StatefulWidget {
  final TransactionEntry? existing;

  const TransactionFormSheet({super.key, this.existing});

  static Future<void> show(
    BuildContext context, {
    TransactionEntry? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => TransactionFormSheet(existing: existing),
    );
  }

  @override
  State<TransactionFormSheet> createState() => _TransactionFormSheetState();
}

class _TransactionFormSheetState extends State<TransactionFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late TransactionType _type;
  late String _category;
  late DateTime _date;
  late TextEditingController _amountCtrl;
  late TextEditingController _noteCtrl;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _type = ex?.type ?? TransactionType.expense;
    _category = ex?.category ??
        (_type == TransactionType.expense ? 'Konsumsi' : 'Gaji');
    _date = ex?.date ?? DateTime.now();
    final formatted = ex != null
        ? NumberFormat.decimalPattern('id_ID').format(ex.amount)
        : '';
    _amountCtrl = TextEditingController(text: formatted);
    _noteCtrl = TextEditingController(text: ex?.note ?? '');
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  List<CategoryMeta> get _availableCategories => _type == TransactionType.expense
      ? CategoryCatalog.expenseCategories
      : CategoryCatalog.incomeCategories;

  void _switchType(TransactionType next) {
    if (_type == next) return;
    setState(() {
      _type = next;
      final validKeys = _availableCategories.map((c) => c.key).toSet();
      if (!validKeys.contains(_category)) {
        _category = _availableCategories.first.key;
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final digits = _amountCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
    final amount = int.tryParse(digits) ?? 0;
    if (amount <= 0) return;

    final controller = context.read<BudgetController>();
    final s = controller.strings;

    if (_isEditing) {
      await controller.updateTransaction(
        widget.existing!.copyWith(
          type: _type,
          amount: amount,
          category: _category,
          note: _noteCtrl.text,
          date: _date,
        ),
      );
    } else {
      await controller.addTransaction(
        type: _type,
        amount: amount,
        category: _category,
        note: _noteCtrl.text,
        date: _date,
      );
    }

    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isEditing ? s.updatedMessage : s.savedMessage),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<BudgetController>();
    final s = controller.strings;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _isEditing ? s.editTransaction : s.addTransaction,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),

              // Income / Expense Toggle
              SegmentedButton<TransactionType>(
                segments: [
                  ButtonSegment(
                    value: TransactionType.expense,
                    label: Text(s.expense),
                    icon: const Icon(Icons.arrow_upward_rounded, size: 18),
                  ),
                  ButtonSegment(
                    value: TransactionType.income,
                    label: Text(s.income),
                    icon: const Icon(Icons.arrow_downward_rounded, size: 18),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (set) => _switchType(set.first),
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith((states) {
                    if (!states.contains(WidgetState.selected)) return null;
                    return _type == TransactionType.income
                        ? AppTheme.emerald.withValues(alpha: 0.16)
                        : AppTheme.rose.withValues(alpha: 0.16);
                  }),
                ),
              ),
              const SizedBox(height: 16),

              // Amount Field
              TextFormField(
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  ThousandsSeparatorInputFormatter(),
                ],
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
                decoration: InputDecoration(
                  labelText: s.amount,
                  prefixText: 'Rp ',
                  prefixStyle: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                validator: (val) {
                  final digits = (val ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                  final parsed = int.tryParse(digits) ?? 0;
                  if (parsed <= 0) return s.amountRequired;
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Category Chips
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
                children: _availableCategories.map((cat) {
                  final selected = _category == cat.key;
                  return ChoiceChip(
                    selected: selected,
                    avatar: Icon(
                      cat.icon,
                      size: 16,
                      color: selected ? Colors.white : cat.color,
                    ),
                    label: Text(s.categoryLabel(cat.key)),
                    selectedColor: cat.color,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : null,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    onSelected: (_) => setState(() => _category = cat.key),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Date picker row
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: s.date,
                    suffixIcon: const Icon(Icons.calendar_today_rounded, size: 18),
                  ),
                  child: Text(
                    AppFormatters.formatDate(_date, isId: s.isId),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Note field
              TextFormField(
                controller: _noteCtrl,
                textCapitalization: TextCapitalization.sentences,
                maxLength: 120,
                decoration: InputDecoration(
                  labelText: s.note,
                  hintText: s.noteHint,
                  counterText: '',
                ),
              ),
              const SizedBox(height: 20),

              FilledButton.icon(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: Icon(_isEditing ? Icons.check_rounded : Icons.add_rounded),
                label: Text(
                  _isEditing ? s.update : s.save,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
