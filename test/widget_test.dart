import 'package:budget_buddy/app.dart';
import 'package:budget_buddy/data/models/budget_model.dart';
import 'package:budget_buddy/data/models/transaction_model.dart';
import 'package:budget_buddy/data/repositories/finance_repository.dart';
import 'package:budget_buddy/state/budget_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Deterministic in-memory repository for fast, FakeAsync-safe widget tests.
/// Real SQLite persistence is verified separately in sqlite_repository_test.dart.
class InMemoryFinanceRepository implements FinanceRepository {
  List<TransactionEntry> _txs = [];
  List<CategoryBudget> _budgets = [];

  @override
  Future<void> init() async {}

  @override
  Future<List<TransactionEntry>> getAllTransactions() async => List.of(_txs);

  @override
  Future<void> upsertTransaction(TransactionEntry entry) async {
    final idx = _txs.indexWhere((e) => e.id == entry.id);
    if (idx >= 0) {
      _txs[idx] = entry;
    } else {
      _txs.add(entry);
    }
  }

  @override
  Future<void> deleteTransaction(String id) async {
    _txs.removeWhere((e) => e.id == id);
  }

  @override
  Future<List<CategoryBudget>> getAllBudgets() async => List.of(_budgets);

  @override
  Future<void> upsertBudget(CategoryBudget budget) async {
    final idx = _budgets.indexWhere((e) => e.category == budget.category);
    if (idx >= 0) {
      _budgets[idx] = budget;
    } else {
      _budgets.add(budget);
    }
  }

  @override
  Future<void> deleteBudget(String category) async {
    _budgets.removeWhere((e) => e.category == category);
  }

  @override
  Future<void> replaceAll({
    required List<TransactionEntry> transactions,
    required List<CategoryBudget> budgets,
  }) async {
    _txs = List.of(transactions);
    _budgets = List.of(budgets);
  }

  @override
  Future<void> clearAll() async {
    _txs = [];
    _budgets = [];
  }

  @override
  Future<void> close() async {}
}

void main() {
  Future<BudgetController> createTestController() async {
    SharedPreferences.setMockInitialValues({});
    final controller = BudgetController(InMemoryFinanceRepository());
    await controller.initialize();
    return controller;
  }

  testWidgets(
      'Full user flow: empty state -> load demo -> add tx -> switch tabs & EN locale',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final controller = await createTestController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(BudgetBuddyApp(controller: controller));
    await tester.pumpAndSettle();

    // Empty state shows quick demo loader
    expect(find.text('BudgetBuddy'), findsOneWidget);
    expect(find.text('Muat Data Demo'), findsOneWidget);

    // Tap quick load demo
    await tester.ensureVisible(find.text('Muat Data Demo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Muat Data Demo'));
    await tester.pumpAndSettle();
    expect(controller.allTransactions.isNotEmpty, isTrue);

    // Open Add Transaction bottom sheet and save a new expense
    await tester.tap(find.text('Catat Transaksi'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, '85000');
    await tester.enterText(find.byType(TextFormField).last, 'Kopi & roti');
    await tester.ensureVisible(find.text('Simpan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(
      controller.allTransactions
          .any((t) => t.note == 'Kopi & roti' && t.amount == 85000),
      isTrue,
    );

    // Navigate to Analytics, Budgets, and Settings tabs
    await tester.tap(find.text('Analitik'));
    await tester.pumpAndSettle();
    expect(find.text('Analitik Keuangan'), findsOneWidget);

    await tester.tap(find.text('Budget'));
    await tester.pumpAndSettle();
    expect(find.text('Anggaran Bulanan'), findsOneWidget);

    // Regression: open & save Budget Limit dialog (verifies TextEditingController lifecycle)
    await tester.tap(find.text('Konsumsi').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '2000000');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(controller.budgetsByCategory['Konsumsi']?.monthlyLimit, 2000000);

    await tester.tap(find.text('Pengaturan'));
    await tester.pumpAndSettle();
    expect(find.text('Pengaturan & Data'), findsOneWidget);

    // Regression: open & save Display Name dialog (verifies TextEditingController lifecycle)
    await tester.tap(find.text('Nama Tampilan'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Mukrim Dev');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(controller.displayName, 'Mukrim Dev');

    // Switch language to EN and verify UI updates live
    await tester.ensureVisible(find.text('EN'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('Settings & Data'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
  });
}
