import 'package:budget_buddy/data/models/budget_model.dart';
import 'package:budget_buddy/data/models/transaction_model.dart';
import 'package:budget_buddy/data/repositories/finance_repository.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class SqliteFinanceRepository implements FinanceRepository {
  static const int _dbVersion = 1;
  static const String _dbName = 'budget_buddy_v2.db';

  final DatabaseFactory? _customFactory;
  final String? _customPath;
  Database? _db;

  SqliteFinanceRepository({
    DatabaseFactory? databaseFactory,
    String? databasePath,
  })  : _customFactory = databaseFactory,
        _customPath = databasePath;

  Database get _database {
    final db = _db;
    if (db == null) {
      throw StateError('SqliteFinanceRepository.init() must be called before use.');
    }
    return db;
  }

  @override
  Future<void> init() async {
    if (_db != null) return;

    final factory = _customFactory ?? databaseFactory;
    final String path;
    if (_customPath != null) {
      path = _customPath;
    } else {
      final dbDir = await factory.getDatabasesPath();
      path = p.join(dbDir, _dbName);
    }

    _db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _dbVersion,
        onCreate: _onCreate,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL CHECK(type IN ('income', 'expense')),
        amount INTEGER NOT NULL CHECK(amount > 0),
        category TEXT NOT NULL,
        note TEXT NOT NULL,
        date TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_transactions_date ON transactions(date DESC, created_at DESC)',
    );
    await db.execute(
      'CREATE INDEX idx_transactions_category ON transactions(category)',
    );
    await db.execute('''
      CREATE TABLE budgets (
        category TEXT PRIMARY KEY,
        monthly_limit INTEGER NOT NULL CHECK(monthly_limit > 0),
        updated_at TEXT NOT NULL
      )
    ''');
  }

  @override
  Future<List<TransactionEntry>> getAllTransactions() async {
    final rows = await _database.query(
      'transactions',
      orderBy: 'date DESC, created_at DESC',
    );
    return rows.map(TransactionEntry.fromMap).toList();
  }

  @override
  Future<void> upsertTransaction(TransactionEntry entry) async {
    await _database.insert(
      'transactions',
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await _database.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<List<CategoryBudget>> getAllBudgets() async {
    final rows = await _database.query(
      'budgets',
      orderBy: 'category ASC',
    );
    return rows.map(CategoryBudget.fromMap).toList();
  }

  @override
  Future<void> upsertBudget(CategoryBudget budget) async {
    await _database.insert(
      'budgets',
      budget.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteBudget(String category) async {
    await _database.delete(
      'budgets',
      where: 'category = ?',
      whereArgs: [category],
    );
  }

  @override
  Future<void> replaceAll({
    required List<TransactionEntry> transactions,
    required List<CategoryBudget> budgets,
  }) async {
    await _database.transaction((txn) async {
      await txn.delete('transactions');
      await txn.delete('budgets');

      final batch = txn.batch();
      for (final tx in transactions) {
        batch.insert(
          'transactions',
          tx.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      for (final b in budgets) {
        batch.insert(
          'budgets',
          b.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  @override
  Future<void> clearAll() async {
    await _database.transaction((txn) async {
      await txn.delete('transactions');
      await txn.delete('budgets');
    });
  }

  @override
  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
