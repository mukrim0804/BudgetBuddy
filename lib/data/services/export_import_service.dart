import 'dart:convert';
import 'dart:typed_data';

import 'package:budget_buddy/core/utils/formatters.dart';
import 'package:budget_buddy/data/models/budget_model.dart';
import 'package:budget_buddy/data/models/transaction_model.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class BackupPayload {
  final int schemaVersion;
  final DateTime exportedAt;
  final List<TransactionEntry> transactions;
  final List<CategoryBudget> budgets;

  const BackupPayload({
    required this.schemaVersion,
    required this.exportedAt,
    required this.transactions,
    required this.budgets,
  });
}

class ExportImportService {
  static const int currentSchemaVersion = 2;

  /// Generates RFC 4180 compliant CSV string with UTF-8 BOM for Excel compatibility.
  static String buildCsv(List<TransactionEntry> transactions) {
    final buffer = StringBuffer('\uFEFF');
    buffer.writeln('ID,Date,Type,Category,Amount_IDR,Note');
    for (final tx in transactions) {
      final cols = [
        _escapeCsv(tx.id),
        _escapeCsv(AppFormatters.toIsoDate(tx.date)),
        _escapeCsv(tx.type.name),
        _escapeCsv(tx.category),
        tx.amount.toString(),
        _escapeCsv(tx.note),
      ];
      buffer.writeln(cols.join(','));
    }
    return buffer.toString();
  }

  static String _escapeCsv(String value) {
    final sanitized = value.replaceAll('\r\n', ' ').replaceAll('\n', ' ');
    if (sanitized.contains(',') || sanitized.contains('"')) {
      return '"${sanitized.replaceAll('"', '""')}"';
    }
    return sanitized;
  }

  static String buildJsonBackup({
    required List<TransactionEntry> transactions,
    required List<CategoryBudget> budgets,
  }) {
    final payload = {
      'app': 'BudgetBuddy',
      'schema_version': currentSchemaVersion,
      'exported_at': DateTime.now().toIso8601String(),
      'transactions': transactions.map((t) => t.toMap()).toList(),
      'budgets': budgets.map((b) => b.toMap()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Validates and parses a JSON backup string; throws [FormatException] on invalid data.
  static BackupPayload parseJsonBackup(String rawJson) {
    final dynamic decoded;
    try {
      decoded = jsonDecode(rawJson);
    } catch (_) {
      throw const FormatException('Invalid JSON format.');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup root must be a JSON object.');
    }

    final version = decoded['schema_version'];
    if (version is! int || version < 1 || version > currentSchemaVersion) {
      throw const FormatException('Unsupported or missing schema_version.');
    }

    final rawTx = decoded['transactions'];
    final rawBudgets = decoded['budgets'];
    if (rawTx is! List || rawBudgets is! List) {
      throw const FormatException('Backup must contain transactions and budgets arrays.');
    }

    final transactions = <TransactionEntry>[];
    for (final item in rawTx) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid transaction object in backup.');
      }
      final entry = TransactionEntry.fromMap(item);
      if (entry.id.trim().isEmpty || entry.amount <= 0) {
        throw const FormatException('Transaction has invalid id or non-positive amount.');
      }
      transactions.add(entry);
    }

    final budgets = <CategoryBudget>[];
    for (final item in rawBudgets) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid budget object in backup.');
      }
      final budget = CategoryBudget.fromMap(item);
      if (budget.category.trim().isEmpty || budget.monthlyLimit <= 0) {
        throw const FormatException('Budget has invalid category or non-positive limit.');
      }
      budgets.add(budget);
    }

    return BackupPayload(
      schemaVersion: version,
      exportedAt:
          DateTime.tryParse(decoded['exported_at'] as String? ?? '') ?? DateTime.now(),
      transactions: transactions,
      budgets: budgets,
    );
  }

  /// Generates an A4 printable financial summary PDF report.
  static Future<Uint8List> buildPdfReport({
    required String displayName,
    required String periodLabel,
    required List<TransactionEntry> transactions,
    required bool isId,
  }) async {
    final doc = pw.Document(
      title: 'BudgetBuddy Financial Report',
      author: displayName,
    );

    int totalIncome = 0;
    int totalExpense = 0;
    for (final tx in transactions) {
      if (tx.isIncome) {
        totalIncome += tx.amount;
      } else {
        totalExpense += tx.amount;
      }
    }
    final netBalance = totalIncome - totalExpense;

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'BudgetBuddy',
                    style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromHex('#0F172A'),
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    isId ? 'Laporan Keuangan Pribadi' : 'Personal Finance Report',
                    style: pw.TextStyle(
                      fontSize: 11,
                      color: PdfColor.fromHex('#475569'),
                    ),
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    displayName,
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
                  ),
                  pw.Text(
                    '${isId ? 'Periode' : 'Period'}: $periodLabel',
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                  pw.Text(
                    '${isId ? 'Dicetak' : 'Generated'}: ${AppFormatters.toIsoDate(DateTime.now())}',
                    style: pw.TextStyle(
                      fontSize: 9,
                      color: PdfColor.fromHex('#64748B'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 18),
          pw.Row(
            children: [
              _pdfMetricCard(
                isId ? 'Saldo Bersih' : 'Net Balance',
                AppFormatters.rupiah(netBalance),
                '#0F172A',
              ),
              pw.SizedBox(width: 10),
              _pdfMetricCard(
                isId ? 'Pemasukan' : 'Income',
                AppFormatters.rupiah(totalIncome),
                '#059669',
              ),
              pw.SizedBox(width: 10),
              _pdfMetricCard(
                isId ? 'Pengeluaran' : 'Expense',
                AppFormatters.rupiah(totalExpense),
                '#E11D48',
              ),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Text(
            isId
                ? 'Daftar Transaksi (${transactions.length})'
                : 'Transactions (${transactions.length})',
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          if (transactions.isEmpty)
            pw.Text(isId ? 'Tidak ada transaksi.' : 'No transactions recorded.')
          else
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
                fontSize: 9,
              ),
              headerDecoration: pw.BoxDecoration(
                color: PdfColor.fromHex('#0F172A'),
              ),
              cellStyle: const pw.TextStyle(fontSize: 9),
              cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
              headers: [
                isId ? 'Tanggal' : 'Date',
                isId ? 'Jenis' : 'Type',
                isId ? 'Kategori' : 'Category',
                isId ? 'Catatan' : 'Note',
                isId ? 'Nominal' : 'Amount',
              ],
              data: transactions
                  .map(
                    (tx) => [
                      AppFormatters.toIsoDate(tx.date),
                      tx.isIncome
                          ? (isId ? 'Pemasukan' : 'Income')
                          : (isId ? 'Pengeluaran' : 'Expense'),
                      tx.category,
                      tx.note.isEmpty ? '-' : tx.note,
                      AppFormatters.rupiah(
                        tx.isIncome ? tx.amount : -tx.amount,
                        withSign: true,
                      ),
                    ],
                  )
                  .toList(),
            ),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _pdfMetricCard(String label, String value, String hex) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColor.fromHex('#CBD5E1')),
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: 9,
                color: PdfColor.fromHex('#64748B'),
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                color: PdfColor.fromHex(hex),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
