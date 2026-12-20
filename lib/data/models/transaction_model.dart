import 'package:budget_buddy/core/utils/formatters.dart';

enum TransactionType { income, expense }

class TransactionEntry {
  final String id;
  final TransactionType type;
  final int amount; // Stored as exact integer (IDR) to eliminate double precision bugs
  final String category;
  final String note;
  final DateTime date;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TransactionEntry({
    required this.id,
    required this.type,
    required this.amount,
    required this.category,
    required this.note,
    required this.date,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isIncome => type == TransactionType.income;
  bool get isExpense => type == TransactionType.expense;

  TransactionEntry copyWith({
    String? id,
    TransactionType? type,
    int? amount,
    String? category,
    String? note,
    DateTime? date,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TransactionEntry(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      note: note ?? this.note,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'type': type.name,
      'amount': amount,
      'category': category,
      'note': note,
      'date': AppFormatters.toIsoDate(date),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory TransactionEntry.fromMap(Map<String, Object?> map) {
    final rawType = (map['type'] as String? ?? 'expense').toLowerCase();
    final type = (rawType == 'income' || rawType == 'pemasukan')
        ? TransactionType.income
        : TransactionType.expense;

    final rawAmount = map['amount'];
    final int amount = rawAmount is int
        ? rawAmount
        : rawAmount is num
            ? rawAmount.round()
            : int.tryParse(rawAmount.toString()) ?? 0;

    final dateStr = map['date'] as String? ?? AppFormatters.toIsoDate(DateTime.now());
    final now = DateTime.now();

    return TransactionEntry(
      id: map['id'] as String,
      type: type,
      amount: amount,
      category: map['category'] as String? ?? 'Lain-lain',
      note: map['note'] as String? ?? '',
      date: AppFormatters.parseIsoDate(dateStr),
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ?? now,
      updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ?? now,
    );
  }
}
