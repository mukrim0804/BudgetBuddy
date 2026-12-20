class CategoryBudget {
  final String category;
  final int monthlyLimit; // Exact integer (IDR)
  final DateTime updatedAt;

  const CategoryBudget({
    required this.category,
    required this.monthlyLimit,
    required this.updatedAt,
  });

  Map<String, Object?> toMap() {
    return {
      'category': category,
      'monthly_limit': monthlyLimit,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory CategoryBudget.fromMap(Map<String, Object?> map) {
    final rawLimit = map['monthly_limit'];
    final int limit = rawLimit is int
        ? rawLimit
        : rawLimit is num
            ? rawLimit.round()
            : int.tryParse(rawLimit.toString()) ?? 0;
    return CategoryBudget(
      category: map['category'] as String,
      monthlyLimit: limit,
      updatedAt:
          DateTime.tryParse(map['updated_at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
