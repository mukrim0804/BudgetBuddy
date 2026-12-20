import 'package:budget_buddy/data/models/budget_model.dart';
import 'package:budget_buddy/data/models/transaction_model.dart';
import 'package:budget_buddy/data/repositories/sqlite_finance_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  late SqliteFinanceRepository repo;

  setUp(() async {
    repo = SqliteFinanceRepository(
      databaseFactory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    await repo.init();
  });

  tearDown(() async {
    await repo.close();
  });

  test('SQLite CRUD: insert, read ordered by date DESC, update, delete', () async {
    final now = DateTime(2026, 12, 20, 10, 0);
    final t1 = TransactionEntry(
      id: 'tx-1',
      type: TransactionType.income,
      amount: 7500000,
      category: 'Gaji',
      note: 'Gaji Desember',
      date: DateTime(2026, 12, 1),
      createdAt: now,
      updatedAt: now,
    );
    final t2 = TransactionEntry(
      id: 'tx-2',
      type: TransactionType.expense,
      amount: 125000,
      category: 'Konsumsi',
      note: 'Makan siang',
      date: DateTime(2026, 12, 15),
      createdAt: now,
      updatedAt: now,
    );

    await repo.upsertTransaction(t1);
    await repo.upsertTransaction(t2);

    var list = await repo.getAllTransactions();
    expect(list.length, 2);
    expect(list.first.id, 'tx-2'); // newer date first
    expect(list.last.amount, 7500000);

    // Update
    await repo.upsertTransaction(t2.copyWith(amount: 150000, note: 'Makan siang tim'));
    list = await repo.getAllTransactions();
    expect(list.first.amount, 150000);
    expect(list.first.note, 'Makan siang tim');

    // Delete
    await repo.deleteTransaction('tx-2');
    list = await repo.getAllTransactions();
    expect(list.length, 1);
    expect(list.single.id, 'tx-1');
  });

  test('SQLite CHECK constraint rejects non-positive amount', () async {
    final now = DateTime(2026, 12, 20);
    final badTx = TransactionEntry(
      id: 'tx-bad',
      type: TransactionType.expense,
      amount: 0,
      category: 'Konsumsi',
      note: 'Invalid zero',
      date: now,
      createdAt: now,
      updatedAt: now,
    );

    expect(
      () => repo.upsertTransaction(badTx),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('SQLite budgets upsert, replaceAll atomically, and clearAll', () async {
    final now = DateTime(2026, 12, 20);
    await repo.upsertBudget(
      CategoryBudget(category: 'Konsumsi', monthlyLimit: 1500000, updatedAt: now),
    );
    var budgets = await repo.getAllBudgets();
    expect(budgets.single.monthlyLimit, 1500000);

    await repo.replaceAll(
      transactions: [
        TransactionEntry(
          id: 'tx-r1',
          type: TransactionType.expense,
          amount: 50000,
          category: 'Transportasi',
          note: 'Ojek',
          date: now,
          createdAt: now,
          updatedAt: now,
        ),
      ],
      budgets: [
        CategoryBudget(category: 'Transportasi', monthlyLimit: 400000, updatedAt: now),
      ],
    );

    final txs = await repo.getAllTransactions();
    budgets = await repo.getAllBudgets();
    expect(txs.length, 1);
    expect(txs.single.id, 'tx-r1');
    expect(budgets.length, 1);
    expect(budgets.single.category, 'Transportasi');

    await repo.clearAll();
    expect(await repo.getAllTransactions(), isEmpty);
    expect(await repo.getAllBudgets(), isEmpty);
  });
}
