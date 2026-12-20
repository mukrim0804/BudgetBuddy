import 'dart:convert';

import 'package:budget_buddy/data/models/budget_model.dart';
import 'package:budget_buddy/data/models/transaction_model.dart';
import 'package:budget_buddy/data/repositories/finance_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Offline local storage fallback for Flutter Web (localStorage via SharedPreferences).
class WebFinanceRepository implements FinanceRepository {
  static const String _txKey = 'budget_buddy_v2_transactions';
  static const String _budgetKey = 'budget_buddy_v2_budgets';

  SharedPreferences? _prefs;
  List<TransactionEntry> _transactions = [];
  List<CategoryBudget> _budgets = [];

  @override
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    final rawTx = _prefs!.getString(_txKey);
    if (rawTx != null && rawTx.isNotEmpty) {
      final decoded = jsonDecode(rawTx) as List<dynamic>;
      _transactions = decoded
          .whereType<Map<String, dynamic>>()
          .map(TransactionEntry.fromMap)
          .toList();
    }
    final rawBudgets = _prefs!.getString(_budgetKey);
    if (rawBudgets != null && rawBudgets.isNotEmpty) {
      final decoded = jsonDecode(rawBudgets) as List<dynamic>;
      _budgets = decoded
          .whereType<Map<String, dynamic>>()
          .map(CategoryBudget.fromMap)
          .toList();
    }
  }

  Future<void> _persist() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(
      _txKey,
      jsonEncode(_transactions.map((e) => e.toMap()).toList()),
    );
    await prefs.setString(
      _budgetKey,
      jsonEncode(_budgets.map((e) => e.toMap()).toList()),
    );
  }

  @override
  Future<List<TransactionEntry>> getAllTransactions() async {
    final copy = List<TransactionEntry>.from(_transactions);
    copy.sort((a, b) {
      final d = b.date.compareTo(a.date);
      return d != 0 ? d : b.createdAt.compareTo(a.createdAt);
    });
    return copy;
  }

  @override
  Future<void> upsertTransaction(TransactionEntry entry) async {
    final idx = _transactions.indexWhere((e) => e.id == entry.id);
    if (idx >= 0) {
      _transactions[idx] = entry;
    } else {
      _transactions.add(entry);
    }
    await _persist();
  }

  @override
  Future<void> deleteTransaction(String id) async {
    _transactions.removeWhere((e) => e.id == id);
    await _persist();
  }

  @override
  Future<List<CategoryBudget>> getAllBudgets() async {
    final copy = List<CategoryBudget>.from(_budgets);
    copy.sort((a, b) => a.category.compareTo(b.category));
    return copy;
  }

  @override
  Future<void> upsertBudget(CategoryBudget budget) async {
    final idx = _budgets.indexWhere((e) => e.category == budget.category);
    if (idx >= 0) {
      _budgets[idx] = budget;
    } else {
      _budgets.add(budget);
    }
    await _persist();
  }

  @override
  Future<void> deleteBudget(String category) async {
    _budgets.removeWhere((e) => e.category == category);
    await _persist();
  }

  @override
  Future<void> replaceAll({
    required List<TransactionEntry> transactions,
    required List<CategoryBudget> budgets,
  }) async {
    _transactions = List<TransactionEntry>.from(transactions);
    _budgets = List<CategoryBudget>.from(budgets);
    await _persist();
  }

  @override
  Future<void> clearAll() async {
    _transactions = [];
    _budgets = [];
    await _persist();
  }

  @override
  Future<void> close() async {}
}
