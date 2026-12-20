import 'package:material_ui/material_ui.dart';

class CategoryMeta {
  final String key;
  final IconData icon;
  final Color color;
  final bool forExpense;
  final bool forIncome;

  const CategoryMeta({
    required this.key,
    required this.icon,
    required this.color,
    this.forExpense = true,
    this.forIncome = false,
  });
}

class CategoryCatalog {
  static const List<CategoryMeta> all = [
    CategoryMeta(
      key: 'Konsumsi',
      icon: Icons.restaurant_rounded,
      color: Color(0xFFF97316),
      forExpense: true,
    ),
    CategoryMeta(
      key: 'Transportasi',
      icon: Icons.directions_car_rounded,
      color: Color(0xFF0EA5E9),
      forExpense: true,
    ),
    CategoryMeta(
      key: 'Tagihan',
      icon: Icons.receipt_long_rounded,
      color: Color(0xFF8B5CF6),
      forExpense: true,
    ),
    CategoryMeta(
      key: 'Kesehatan',
      icon: Icons.favorite_rounded,
      color: Color(0xFFE11D48),
      forExpense: true,
    ),
    CategoryMeta(
      key: 'Hiburan',
      icon: Icons.movie_rounded,
      color: Color(0xFFEC4899),
      forExpense: true,
    ),
    CategoryMeta(
      key: 'Tabungan',
      icon: Icons.savings_rounded,
      color: Color(0xFF14B8A6),
      forExpense: true,
      forIncome: true,
    ),
    CategoryMeta(
      key: 'Gaji',
      icon: Icons.account_balance_wallet_rounded,
      color: Color(0xFF10B981),
      forExpense: false,
      forIncome: true,
    ),
    CategoryMeta(
      key: 'Freelance',
      icon: Icons.laptop_mac_rounded,
      color: Color(0xFF4F46E5),
      forExpense: false,
      forIncome: true,
    ),
    CategoryMeta(
      key: 'Lain-lain',
      icon: Icons.category_rounded,
      color: Color(0xFF64748B),
      forExpense: true,
      forIncome: true,
    ),
  ];

  static List<CategoryMeta> get expenseCategories =>
      all.where((c) => c.forExpense).toList();

  static List<CategoryMeta> get incomeCategories =>
      all.where((c) => c.forIncome).toList();

  static CategoryMeta byKey(String key) {
    return all.firstWhere(
      (c) => c.key == key,
      orElse: () => all.last,
    );
  }
}
