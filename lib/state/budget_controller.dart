import 'package:budget_buddy/core/l10n/app_strings.dart';
import 'package:budget_buddy/core/utils/formatters.dart';
import 'package:budget_buddy/data/models/budget_model.dart';
import 'package:budget_buddy/data/models/transaction_model.dart';
import 'package:budget_buddy/data/repositories/finance_repository.dart';
import 'package:budget_buddy/data/services/demo_data_seeder.dart';
import 'package:budget_buddy/data/services/export_import_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

enum SortOrder { newest, oldest, highest, lowest }

class MonthlyTrendPoint {
  final int year;
  final int month;
  final int income;
  final int expense;

  const MonthlyTrendPoint({
    required this.year,
    required this.month,
    required this.income,
    required this.expense,
  });
}

class BudgetProgress {
  final String category;
  final int spent;
  final int? limit;

  const BudgetProgress({
    required this.category,
    required this.spent,
    required this.limit,
  });

  double get ratio => (limit == null || limit! <= 0) ? 0 : spent / limit!;
  bool get isOverBudget => limit != null && limit! > 0 && spent > limit!;
  bool get isNearLimit => limit != null && limit! > 0 && ratio >= 0.75 && !isOverBudget;
}

class BudgetController extends ChangeNotifier {
  static const _prefTheme = 'bb_theme_mode';
  static const _prefLocale = 'bb_locale';
  static const _prefName = 'bb_display_name';
  static const _uuid = Uuid();

  final FinanceRepository _repo;
  SharedPreferences? _prefs;

  bool _isLoading = true;
  List<TransactionEntry> _allTransactions = [];
  Map<String, CategoryBudget> _budgetsByCategory = {};

  PeriodMode _periodMode = PeriodMode.monthly;
  DateTime _anchorDate = DateTime.now();
  String? _categoryFilter; // null = all
  TransactionType? _typeFilter; // null = all
  SortOrder _sortOrder = SortOrder.newest;
  String _searchQuery = '';

  ThemeMode _themeMode = ThemeMode.system;
  String _localeCode = 'id';
  String _displayName = 'Mukrim';

  BudgetController(this._repo);

  bool get isLoading => _isLoading;
  List<TransactionEntry> get allTransactions => List.unmodifiable(_allTransactions);
  Map<String, CategoryBudget> get budgetsByCategory =>
      Map.unmodifiable(_budgetsByCategory);

  PeriodMode get periodMode => _periodMode;
  DateTime get anchorDate => _anchorDate;
  String? get categoryFilter => _categoryFilter;
  TransactionType? get typeFilter => _typeFilter;
  SortOrder get sortOrder => _sortOrder;
  String get searchQuery => _searchQuery;

  ThemeMode get themeMode => _themeMode;
  String get localeCode => _localeCode;
  String get displayName => _displayName;
  AppStrings get strings => AppStrings(_localeCode);

  bool get hasActiveFilters =>
      _categoryFilter != null ||
      _typeFilter != null ||
      _sortOrder != SortOrder.newest ||
      _searchQuery.trim().isNotEmpty;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    await _repo.init();
    _prefs = await SharedPreferences.getInstance();

    final savedTheme = _prefs?.getString(_prefTheme);
    if (savedTheme == 'light') {
      _themeMode = ThemeMode.light;
    } else if (savedTheme == 'dark') {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.system;
    }

    _localeCode = _prefs?.getString(_prefLocale) ?? 'id';
    _displayName = _prefs?.getString(_prefName) ?? 'Mukrim';

    await reloadData();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> reloadData() async {
    _allTransactions = await _repo.getAllTransactions();
    final budgets = await _repo.getAllBudgets();
    _budgetsByCategory = {for (final b in budgets) b.category: b};
    notifyListeners();
  }

  // --- Filtered & aggregated views ---

  List<TransactionEntry> get periodTransactions {
    final range = AppFormatters.rangeFor(_periodMode, _anchorDate);
    return _allTransactions.where((tx) => range.contains(tx.date)).toList();
  }

  List<TransactionEntry> get visibleTransactions {
    final q = _searchQuery.trim().toLowerCase();
    final filtered = periodTransactions.where((tx) {
      if (_typeFilter != null && tx.type != _typeFilter) return false;
      if (_categoryFilter != null && tx.category != _categoryFilter) return false;
      if (q.isNotEmpty) {
        final matchNote = tx.note.toLowerCase().contains(q);
        final matchCat = tx.category.toLowerCase().contains(q) ||
            strings.categoryLabel(tx.category).toLowerCase().contains(q);
        if (!matchNote && !matchCat) return false;
      }
      return true;
    }).toList();

    switch (_sortOrder) {
      case SortOrder.newest:
        filtered.sort((a, b) {
          final d = b.date.compareTo(a.date);
          return d != 0 ? d : b.createdAt.compareTo(a.createdAt);
        });
      case SortOrder.oldest:
        filtered.sort((a, b) {
          final d = a.date.compareTo(b.date);
          return d != 0 ? d : a.createdAt.compareTo(b.createdAt);
        });
      case SortOrder.highest:
        filtered.sort((a, b) => b.amount.compareTo(a.amount));
      case SortOrder.lowest:
        filtered.sort((a, b) => a.amount.compareTo(b.amount));
    }
    return filtered;
  }

  int get totalIncome => visibleTransactions
      .where((t) => t.isIncome)
      .fold(0, (sum, t) => sum + t.amount);

  int get totalExpense => visibleTransactions
      .where((t) => t.isExpense)
      .fold(0, (sum, t) => sum + t.amount);

  int get netBalance => totalIncome - totalExpense;

  Map<String, int> get expenseByCategory {
    final map = <String, int>{};
    for (final tx in periodTransactions) {
      if (!tx.isExpense) continue;
      map[tx.category] = (map[tx.category] ?? 0) + tx.amount;
    }
    final sorted = map.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Map<String, int>.fromEntries(sorted);
  }

  List<MonthlyTrendPoint> get sixMonthTrend {
    final points = <MonthlyTrendPoint>[];
    final base = DateTime(_anchorDate.year, _anchorDate.month, 1);
    for (int offset = -5; offset <= 0; offset++) {
      final monthDate = DateTime(base.year, base.month + offset, 1);
      int inc = 0;
      int exp = 0;
      for (final tx in _allTransactions) {
        if (tx.date.year == monthDate.year && tx.date.month == monthDate.month) {
          if (tx.isIncome) {
            inc += tx.amount;
          } else {
            exp += tx.amount;
          }
        }
      }
      points.add(MonthlyTrendPoint(
        year: monthDate.year,
        month: monthDate.month,
        income: inc,
        expense: exp,
      ));
    }
    return points;
  }

  /// Monthly budget progress for the active anchor month.
  List<BudgetProgress> monthlyBudgetProgress(List<String> expenseCategoryKeys) {
    final monthSpent = <String, int>{};
    for (final tx in _allTransactions) {
      if (tx.isExpense &&
          tx.date.year == _anchorDate.year &&
          tx.date.month == _anchorDate.month) {
        monthSpent[tx.category] = (monthSpent[tx.category] ?? 0) + tx.amount;
      }
    }

    final list = expenseCategoryKeys.map((cat) {
      return BudgetProgress(
        category: cat,
        spent: monthSpent[cat] ?? 0,
        limit: _budgetsByCategory[cat]?.monthlyLimit,
      );
    }).toList();

    // Sort: over-budget first, then those with limits by highest ratio, then unset
    list.sort((a, b) {
      final aHas = a.limit != null ? 1 : 0;
      final bHas = b.limit != null ? 1 : 0;
      if (aHas != bHas) return bHas.compareTo(aHas);
      return b.ratio.compareTo(a.ratio);
    });
    return list;
  }

  // --- Mutations ---

  Future<TransactionEntry> addTransaction({
    required TransactionType type,
    required int amount,
    required String category,
    required String note,
    required DateTime date,
  }) async {
    final now = DateTime.now();
    final entry = TransactionEntry(
      id: _uuid.v4(),
      type: type,
      amount: amount,
      category: category,
      note: note.trim(),
      date: DateTime(date.year, date.month, date.day),
      createdAt: now,
      updatedAt: now,
    );
    await _repo.upsertTransaction(entry);
    await reloadData();
    return entry;
  }

  Future<void> updateTransaction(TransactionEntry updated) async {
    final normalized = updated.copyWith(
      note: updated.note.trim(),
      date: DateTime(updated.date.year, updated.date.month, updated.date.day),
      updatedAt: DateTime.now(),
    );
    await _repo.upsertTransaction(normalized);
    await reloadData();
  }

  Future<void> deleteTransaction(String id) async {
    await _repo.deleteTransaction(id);
    await reloadData();
  }

  Future<void> restoreTransaction(TransactionEntry entry) async {
    await _repo.upsertTransaction(entry);
    await reloadData();
  }

  Future<void> setBudgetLimit(String category, int monthlyLimit) async {
    await _repo.upsertBudget(
      CategoryBudget(
        category: category,
        monthlyLimit: monthlyLimit,
        updatedAt: DateTime.now(),
      ),
    );
    await reloadData();
  }

  Future<void> removeBudgetLimit(String category) async {
    await _repo.deleteBudget(category);
    await reloadData();
  }

  Future<void> loadDemoData() async {
    final demo = DemoDataSeeder.build();
    await _repo.replaceAll(
      transactions: demo.transactions,
      budgets: demo.budgets,
    );
    _periodMode = PeriodMode.monthly;
    _anchorDate = DateTime.now();
    resetFilters();
    await reloadData();
  }

  Future<BackupPayload> importJsonBackup(String rawJson) async {
    final payload = ExportImportService.parseJsonBackup(rawJson);
    await _repo.replaceAll(
      transactions: payload.transactions,
      budgets: payload.budgets,
    );
    await reloadData();
    return payload;
  }

  Future<void> resetAllData() async {
    await _repo.clearAll();
    await reloadData();
  }

  // --- Filters & Navigation ---

  void setPeriodMode(PeriodMode mode) {
    _periodMode = mode;
    notifyListeners();
  }

  void shiftPeriod(int delta) {
    _anchorDate = AppFormatters.shiftAnchor(_periodMode, _anchorDate, delta);
    notifyListeners();
  }

  void setAnchorDate(DateTime date) {
    _anchorDate = DateTime(date.year, date.month, date.day);
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilters({
    String? category,
    TransactionType? type,
    SortOrder? sortOrder,
  }) {
    _categoryFilter = category;
    _typeFilter = type;
    if (sortOrder != null) _sortOrder = sortOrder;
    notifyListeners();
  }

  void resetFilters() {
    _categoryFilter = null;
    _typeFilter = null;
    _sortOrder = SortOrder.newest;
    _searchQuery = '';
    notifyListeners();
  }

  // --- Settings ---

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _prefs?.setString(_prefTheme, mode.name);
  }

  Future<void> setLocaleCode(String code) async {
    _localeCode = (code == 'en') ? 'en' : 'id';
    notifyListeners();
    await _prefs?.setString(_prefLocale, _localeCode);
  }

  Future<void> setDisplayName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _displayName = trimmed;
    notifyListeners();
    await _prefs?.setString(_prefName, _displayName);
  }
}
