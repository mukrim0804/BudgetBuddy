import 'package:budget_buddy/core/theme/app_theme.dart';
import 'package:budget_buddy/core/utils/formatters.dart';
import 'package:budget_buddy/data/services/export_import_service.dart';
import 'package:budget_buddy/data/services/file_export_helper.dart';
import 'package:budget_buddy/state/budget_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _editNameDialog(BuildContext context, BudgetController c) {
    return showDialog<void>(
      context: context,
      builder: (_) => _EditNameDialog(controller: c),
    );
  }

  Future<void> _exportCsv(BuildContext context, BudgetController c) async {
    final csv = ExportImportService.buildCsv(c.allTransactions);
    final stamp = AppFormatters.toIsoDate(DateTime.now());
    await FileExportHelper.shareTextFile(
      content: csv,
      fileName: 'budgetbuddy_$stamp.csv',
      mimeType: 'text/csv',
      subject: 'BudgetBuddy CSV Export',
    );
  }

  Future<void> _exportPdf(BuildContext context, BudgetController c) async {
    final s = c.strings;
    final periodLabel = AppFormatters.formatPeriodLabel(
      c.periodMode,
      c.anchorDate,
      isId: s.isId,
    );
    final bytes = await ExportImportService.buildPdfReport(
      displayName: c.displayName,
      periodLabel: periodLabel,
      transactions: c.visibleTransactions,
      isId: s.isId,
    );
    final stamp = AppFormatters.toIsoDate(DateTime.now());
    await FileExportHelper.sharePdfBytes(
      bytes: bytes,
      fileName: 'budgetbuddy_report_$stamp.pdf',
    );
  }

  Future<void> _backupJson(BuildContext context, BudgetController c) async {
    final json = ExportImportService.buildJsonBackup(
      transactions: c.allTransactions,
      budgets: c.budgetsByCategory.values.toList(),
    );
    final stamp = AppFormatters.toIsoDate(DateTime.now());
    await FileExportHelper.shareTextFile(
      content: json,
      fileName: 'budgetbuddy_backup_$stamp.json',
      mimeType: 'application/json',
      subject: 'BudgetBuddy JSON Backup',
    );
  }

  Future<void> _restoreJson(BuildContext context, BudgetController c) async {
    final s = c.strings;
    try {
      final raw = await FileExportHelper.pickJsonFileContent();
      if (raw == null) return;
      final payload = await c.importJsonBackup(raw);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            s.isId
                ? 'Berhasil memulihkan ${payload.transactions.length} transaksi & ${payload.budgets.length} anggaran.'
                : 'Restored ${payload.transactions.length} transactions & ${payload.budgets.length} budgets.',
          ),
        ),
      );
    } on FormatException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppTheme.rose,
          content: Text(e.message),
        ),
      );
    }
  }

  Future<void> _confirmReset(BuildContext context, BudgetController c) async {
    final s = c.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(s.resetConfirmTitle),
        content: Text(s.resetConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.rose),
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: Text(s.delete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await c.resetAllData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<BudgetController>();
    final s = c.strings;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          title: Text(s.settingsTitle),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Offline-First Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.emerald.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.emerald.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.verified_user_rounded,
                        color: AppTheme.emeraldDark, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.offlineBadge,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.emeraldDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Profile Section
              _SectionHeader(s.profileSection),
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppTheme.indigo,
                    foregroundColor: Colors.white,
                    child: Icon(Icons.person_rounded),
                  ),
                  title: Text(s.displayName),
                  subtitle: Text(
                    c.displayName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  trailing: const Icon(Icons.edit_outlined, size: 20),
                  onTap: () => _editNameDialog(context, c),
                ),
              ),
              const SizedBox(height: 16),

              // Appearance & Language
              _SectionHeader(s.appearanceSection),
              Card(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(s.theme,
                              style: const TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          SegmentedButton<ThemeMode>(
                            showSelectedIcon: false,
                            segments: [
                              ButtonSegment(
                                value: ThemeMode.system,
                                label: Text(s.themeSystem),
                              ),
                              ButtonSegment(
                                value: ThemeMode.light,
                                label: Text(s.themeLight),
                              ),
                              ButtonSegment(
                                value: ThemeMode.dark,
                                label: Text(s.themeDark),
                              ),
                            ],
                            selected: {c.themeMode},
                            onSelectionChanged: (set) => c.setThemeMode(set.first),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(s.language,
                                style: const TextStyle(fontWeight: FontWeight.w700)),
                          ),
                          SegmentedButton<String>(
                            showSelectedIcon: false,
                            segments: const [
                              ButtonSegment(value: 'id', label: Text('ID')),
                              ButtonSegment(value: 'en', label: Text('EN')),
                            ],
                            selected: {c.localeCode},
                            onSelectionChanged: (set) => c.setLocaleCode(set.first),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Export, Backup & Demo
              _SectionHeader(s.dataPortability),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.table_chart_outlined,
                          color: AppTheme.indigo),
                      title: Text(s.exportCsv),
                      subtitle: Text(s.exportCsvSub),
                      onTap: () => _exportCsv(context, c),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.picture_as_pdf_outlined,
                          color: AppTheme.rose),
                      title: Text(s.exportPdf),
                      subtitle: Text(s.exportPdfSub),
                      onTap: () => _exportPdf(context, c),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.cloud_download_outlined,
                          color: AppTheme.emeraldDark),
                      title: Text(s.backupJson),
                      subtitle: Text(s.backupJsonSub),
                      onTap: () => _backupJson(context, c),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.upload_file_outlined,
                          color: AppTheme.amber),
                      title: Text(s.restoreJson),
                      subtitle: Text(s.restoreJsonSub),
                      onTap: () => _restoreJson(context, c),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.auto_awesome_rounded,
                          color: AppTheme.indigoLight),
                      title: Text(s.demoDataTitle),
                      subtitle: Text(s.demoDataSub),
                      onTap: () async {
                        await c.loadDemoData();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            behavior: SnackBarBehavior.floating,
                            content: Text(
                              s.isId
                                  ? 'Data demo 3 bulan berhasil dimuat.'
                                  : '3-month demo dataset loaded.',
                            ),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading:
                          const Icon(Icons.delete_forever_outlined, color: AppTheme.rose),
                      title: Text(
                        s.resetDataTitle,
                        style: const TextStyle(
                          color: AppTheme.rose,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(s.resetDataSub),
                      onTap: () => _confirmReset(context, c),
                    ),
                  ],
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }
}

class _EditNameDialog extends StatefulWidget {
  final BudgetController controller;

  const _EditNameDialog({required this.controller});

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.controller.displayName);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.controller.strings;
    return AlertDialog(
      title: Text(s.displayName),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: () async {
            await widget.controller.setDisplayName(_ctrl.text);
            if (context.mounted) Navigator.of(context).pop();
          },
          child: Text(s.save),
        ),
      ],
    );
  }
}
