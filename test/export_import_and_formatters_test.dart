import 'package:budget_buddy/core/utils/formatters.dart';
import 'package:budget_buddy/data/models/budget_model.dart';
import 'package:budget_buddy/data/models/transaction_model.dart';
import 'package:budget_buddy/data/services/export_import_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppFormatters', () {
    test('formats exact integer Rupiah without decimal artifacts', () {
      expect(AppFormatters.rupiah(0), 'Rp 0');
      expect(AppFormatters.rupiah(1250000), 'Rp 1.250.000');
      expect(AppFormatters.rupiah(50000, withSign: true), '+Rp 50.000');
      expect(AppFormatters.rupiah(-75000, withSign: true), '-Rp 75.000');
    });

    test('computes accurate ISO weekly, monthly, and yearly date ranges', () {
      // 2026-12-20 is a Sunday -> week starts Monday 2026-12-14, ends Sunday 2026-12-20
      final sunday = DateTime(2026, 12, 20);
      final week = AppFormatters.rangeFor(PeriodMode.weekly, sunday);
      expect(week.start, DateTime(2026, 12, 14));
      expect(week.end, DateTime(2026, 12, 20));

      final febLeap = AppFormatters.rangeFor(PeriodMode.monthly, DateTime(2024, 2, 10));
      expect(febLeap.start, DateTime(2024, 2, 1));
      expect(febLeap.end, DateTime(2024, 2, 29));

      final year = AppFormatters.rangeFor(PeriodMode.yearly, sunday);
      expect(year.start, DateTime(2026, 1, 1));
      expect(year.end, DateTime(2026, 12, 31));
    });
  });

  group('ExportImportService', () {
    final now = DateTime(2026, 12, 20);
    final sampleTx = [
      TransactionEntry(
        id: 'tx-csv-1',
        type: TransactionType.expense,
        amount: 45000,
        category: 'Konsumsi',
        note: 'Nasi goreng, es teh "manis"',
        date: now,
        createdAt: now,
        updatedAt: now,
      ),
    ];
    final sampleBudgets = [
      CategoryBudget(category: 'Konsumsi', monthlyLimit: 1200000, updatedAt: now),
    ];

    test('CSV export includes UTF-8 BOM and RFC 4180 quote escaping', () {
      final csv = ExportImportService.buildCsv(sampleTx);
      expect(csv.startsWith('\uFEFFID,Date,Type,Category,Amount_IDR,Note'), isTrue);
      expect(csv, contains('"Nasi goreng, es teh ""manis"""'));
      expect(csv, contains('45000'));
    });

    test('JSON backup round-trip succeeds and rejects malformed payloads', () {
      final raw = ExportImportService.buildJsonBackup(
        transactions: sampleTx,
        budgets: sampleBudgets,
      );
      final parsed = ExportImportService.parseJsonBackup(raw);
      expect(parsed.schemaVersion, ExportImportService.currentSchemaVersion);
      expect(parsed.transactions.length, 1);
      expect(parsed.transactions.single.amount, 45000);
      expect(parsed.budgets.single.monthlyLimit, 1200000);

      expect(
        () => ExportImportService.parseJsonBackup('{"schema_version": 99}'),
        throwsFormatException,
      );
      expect(
        () => ExportImportService.parseJsonBackup('not-json'),
        throwsFormatException,
      );
    });

    test('PDF report builds valid PDF document bytes', () async {
      final bytes = await ExportImportService.buildPdfReport(
        displayName: 'Mukrim',
        periodLabel: 'Desember 2026',
        transactions: sampleTx,
        isId: true,
      );
      expect(bytes.length, greaterThan(500));
      // PDF magic header "%PDF-"
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    });
  });
}
