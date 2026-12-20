import 'package:budget_buddy/data/models/budget_model.dart';
import 'package:budget_buddy/data/models/transaction_model.dart';

abstract class FinanceRepository {
  Future<void> init();

  Future<List<TransactionEntry>> getAllTransactions();
  Future<void> upsertTransaction(TransactionEntry entry);
  Future<void> deleteTransaction(String id);

  Future<List<CategoryBudget>> getAllBudgets();
  Future<void> upsertBudget(CategoryBudget budget);
  Future<void> deleteBudget(String category);

  /// Atomically replaces all transactions and budgets (used for JSON restore & Demo seed).
  Future<void> replaceAll({
    required List<TransactionEntry> transactions,
    required List<CategoryBudget> budgets,
  });

  Future<void> clearAll();
  Future<void> close();
}
