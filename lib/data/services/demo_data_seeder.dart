import 'package:budget_buddy/data/models/budget_model.dart';
import 'package:budget_buddy/data/models/transaction_model.dart';
import 'package:uuid/uuid.dart';

class DemoDataset {
  final List<TransactionEntry> transactions;
  final List<CategoryBudget> budgets;

  const DemoDataset({required this.transactions, required this.budgets});
}

class DemoDataSeeder {
  static const _uuid = Uuid();

  static DemoDataset build({DateTime? referenceDate}) {
    final now = referenceDate ?? DateTime.now();
    final y = now.year;
    final m = now.month;
    final todayDay = now.day.clamp(1, 28);

    TransactionEntry tx(
      int monthOffset,
      int day,
      TransactionType type,
      int amount,
      String category,
      String note,
    ) {
      final rawMonth = DateTime(y, m + monthOffset, 1);
      final maxDay = DateTime(rawMonth.year, rawMonth.month + 1, 0).day;
      final clampedDay = day.clamp(1, maxDay);
      final date = DateTime(rawMonth.year, rawMonth.month, clampedDay);
      return TransactionEntry(
        id: _uuid.v4(),
        type: type,
        amount: amount,
        category: category,
        note: note,
        date: date,
        createdAt: date,
        updatedAt: date,
      );
    }

    final transactions = <TransactionEntry>[
      // Current month
      tx(0, 1, TransactionType.income, 7500000, 'Gaji', 'Gaji bulanan'),
      tx(0, 3, TransactionType.expense, 950000, 'Tagihan', 'Listrik, air & internet fiber'),
      tx(0, 4, TransactionType.expense, 320000, 'Konsumsi', 'Belanja bahan makanan mingguan'),
      tx(0, 6, TransactionType.expense, 185000, 'Transportasi', 'BBM & parkir'),
      tx(0, 8, TransactionType.income, 1800000, 'Freelance', 'Maintenance API client'),
      tx(0, 10, TransactionType.expense, 1500000, 'Tabungan', 'Transfer dana darurat'),
      tx(0, 12, TransactionType.expense, 275000, 'Kesehatan', 'Vitamin & cek rutin'),
      tx(0, 14, TransactionType.expense, 410000, 'Konsumsi', 'Makan siang tim & kopi'),
      tx(0, 16, TransactionType.expense, 240000, 'Hiburan', 'Nonton bioskop & langganan'),
      tx(0, todayDay, TransactionType.expense, 95000, 'Konsumsi', 'Makan malam & buah'),
      tx(0, todayDay, TransactionType.expense, 65000, 'Transportasi', 'Ojek online'),

      // Previous month (-1)
      tx(-1, 1, TransactionType.income, 7500000, 'Gaji', 'Gaji bulanan'),
      tx(-1, 5, TransactionType.expense, 920000, 'Tagihan', 'Internet & utilitas rumah'),
      tx(-1, 9, TransactionType.expense, 1380000, 'Konsumsi', 'Kebutuhan dapur & makan harian'),
      tx(-1, 14, TransactionType.expense, 540000, 'Transportasi', 'BBM & servis rutin motor'),
      tx(-1, 18, TransactionType.income, 1250000, 'Freelance', 'Landing page UMKM'),
      tx(-1, 20, TransactionType.expense, 1600000, 'Tabungan', 'Investasi reksa dana'),
      tx(-1, 24, TransactionType.expense, 310000, 'Hiburan', 'Buku teknis & kafe'),

      // 2 months ago (-2)
      tx(-2, 1, TransactionType.income, 7200000, 'Gaji', 'Gaji bulanan'),
      tx(-2, 6, TransactionType.expense, 890000, 'Tagihan', 'Utilitas bulanan'),
      tx(-2, 11, TransactionType.expense, 1450000, 'Konsumsi', 'Belanja bulanan & makan'),
      tx(-2, 15, TransactionType.expense, 420000, 'Transportasi', 'BBM & tol'),
      tx(-2, 22, TransactionType.expense, 1400000, 'Tabungan', 'Alokasi tabungan'),
      tx(-2, 25, TransactionType.expense, 450000, 'Kesehatan', 'Periksa gigi'),
    ];

    final budgets = <CategoryBudget>[
      CategoryBudget(category: 'Konsumsi', monthlyLimit: 1500000, updatedAt: now),
      CategoryBudget(category: 'Transportasi', monthlyLimit: 500000, updatedAt: now),
      CategoryBudget(category: 'Tagihan', monthlyLimit: 1000000, updatedAt: now),
      CategoryBudget(category: 'Kesehatan', monthlyLimit: 400000, updatedAt: now),
      CategoryBudget(category: 'Hiburan', monthlyLimit: 350000, updatedAt: now),
    ];

    return DemoDataset(transactions: transactions, budgets: budgets);
  }
}
