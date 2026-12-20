class AppStrings {
  final String localeCode; // 'id' or 'en'

  const AppStrings(this.localeCode);

  bool get isId => localeCode == 'id';

  String get appTitle => 'BudgetBuddy';
  String get navDashboard => isId ? 'Beranda' : 'Home';
  String get navAnalytics => isId ? 'Analitik' : 'Analytics';
  String get navBudgets => isId ? 'Budget' : 'Budgets';
  String get navSettings => isId ? 'Pengaturan' : 'Settings';

  String get netBalance => isId ? 'Saldo Bersih' : 'Net Balance';
  String get income => isId ? 'Pemasukan' : 'Income';
  String get expense => isId ? 'Pengeluaran' : 'Expense';
  String get all => isId ? 'Semua' : 'All';

  String get periodDaily => isId ? 'Harian' : 'Daily';
  String get periodWeekly => isId ? 'Mingguan' : 'Weekly';
  String get periodMonthly => isId ? 'Bulanan' : 'Monthly';
  String get periodYearly => isId ? 'Tahunan' : 'Yearly';

  String get searchHint =>
      isId ? 'Cari catatan atau kategori...' : 'Search notes or categories...';
  String get filterAndSort => isId ? 'Filter & Urutkan' : 'Filter & Sort';
  String get resetFilter => isId ? 'Reset' : 'Reset';
  String get apply => isId ? 'Terapkan' : 'Apply';
  String get sortNewest => isId ? 'Terbaru' : 'Newest';
  String get sortOldest => isId ? 'Terlama' : 'Oldest';
  String get sortHighest => isId ? 'Nominal Terbesar' : 'Highest Amount';
  String get sortLowest => isId ? 'Nominal Terkecil' : 'Lowest Amount';
  String get transactionType => isId ? 'Jenis Transaksi' : 'Transaction Type';
  String get category => isId ? 'Kategori' : 'Category';
  String get sortBy => isId ? 'Urutkan' : 'Sort By';

  String get addTransaction => isId ? 'Catat Transaksi' : 'Add Transaction';
  String get editTransaction => isId ? 'Edit Transaksi' : 'Edit Transaction';
  String get amount => isId ? 'Nominal (Rp)' : 'Amount (IDR)';
  String get amountRequired =>
      isId ? 'Masukkan nominal lebih dari 0' : 'Enter an amount greater than 0';
  String get date => isId ? 'Tanggal' : 'Date';
  String get note => isId ? 'Catatan (opsional)' : 'Note (optional)';
  String get noteHint =>
      isId ? 'Contoh: Makan siang warteg' : 'e.g. Lunch at cafe';
  String get save => isId ? 'Simpan' : 'Save';
  String get update => isId ? 'Perbarui' : 'Update';
  String get cancel => isId ? 'Batal' : 'Cancel';
  String get delete => isId ? 'Hapus' : 'Delete';
  String get undo => isId ? 'Urungkan' : 'Undo';
  String get deletedMessage =>
      isId ? 'Transaksi dihapus' : 'Transaction deleted';
  String get savedMessage =>
      isId ? 'Transaksi tersimpan' : 'Transaction saved';
  String get updatedMessage =>
      isId ? 'Transaksi diperbarui' : 'Transaction updated';

  String get emptyTransactionsTitle =>
      isId ? 'Belum ada transaksi' : 'No transactions yet';
  String get emptyTransactionsSubtitle => isId
      ? 'Ketuk tombol + untuk mencatat pemasukan atau pengeluaran, atau muat Data Demo di Pengaturan.'
      : 'Tap + to record income or expenses, or load Demo Data from Settings.';
  String get loadDemoQuick => isId ? 'Muat Data Demo' : 'Load Demo Data';

  // Analytics
  String get analyticsTitle => isId ? 'Analitik Keuangan' : 'Financial Analytics';
  String get expenseByCategory =>
      isId ? 'Pengeluaran per Kategori' : 'Expenses by Category';
  String get cashflowTrend =>
      isId ? 'Tren Pemasukan vs Pengeluaran (6 Bulan)' : 'Income vs Expense Trend (6 Months)';
  String get topSpendingCategory =>
      isId ? 'Kategori Pengeluaran Terbesar' : 'Top Spending Category';
  String get savingsRate => isId ? 'Rasio Tabungan' : 'Savings Rate';
  String get transactionCount => isId ? 'Total Transaksi' : 'Transactions';
  String get noExpenseData =>
      isId ? 'Belum ada data pengeluaran pada periode ini.' : 'No expense data for this period.';

  // Budgets
  String get budgetsTitle => isId ? 'Anggaran Bulanan' : 'Monthly Budgets';
  String get budgetSummary =>
      isId ? 'Total Terpakai Bulan Ini' : 'Spent This Month';
  String get setBudgetLimit =>
      isId ? 'Atur Limit Bulanan' : 'Set Monthly Limit';
  String get monthlyLimit => isId ? 'Batas Bulanan (Rp)' : 'Monthly Limit (IDR)';
  String get removeBudget => isId ? 'Hapus Limit' : 'Remove Limit';
  String get overBudget => isId ? 'Melebihi batas!' : 'Over budget!';
  String get nearLimit => isId ? 'Mendekati batas' : 'Near limit';
  String get onTrack => isId ? 'Aman' : 'On track';
  String get noLimitSet => isId ? 'Belum diatur' : 'Not set';
  String get remaining => isId ? 'Sisa' : 'Remaining';
  String get exceededBy => isId ? 'Lebih' : 'Exceeded by';

  // Settings
  String get settingsTitle => isId ? 'Pengaturan & Data' : 'Settings & Data';
  String get profileSection => isId ? 'Profil Lokal' : 'Local Profile';
  String get displayName => isId ? 'Nama Tampilan' : 'Display Name';
  String get appearanceSection => isId ? 'Tampilan & Bahasa' : 'Appearance & Language';
  String get theme => isId ? 'Tema' : 'Theme';
  String get themeSystem => isId ? 'Sistem' : 'System';
  String get themeLight => isId ? 'Terang' : 'Light';
  String get themeDark => isId ? 'Gelap' : 'Dark';
  String get language => isId ? 'Bahasa' : 'Language';
  String get dataPortability =>
      isId ? 'Ekspor, Backup & Demo' : 'Export, Backup & Demo';
  String get exportCsv => isId ? 'Ekspor CSV' : 'Export CSV';
  String get exportCsvSub => isId
      ? 'Unduh atau bagikan seluruh transaksi dalam format spreadsheet CSV'
      : 'Download or share all transactions as a CSV spreadsheet';
  String get exportPdf => isId ? 'Ekspor Laporan PDF' : 'Export PDF Report';
  String get exportPdfSub => isId
      ? 'Buat ringkasan saldo, anggaran, & tabel transaksi siap cetak'
      : 'Generate a printable summary & transaction report';
  String get backupJson => isId ? 'Backup JSON' : 'Backup JSON';
  String get backupJsonSub => isId
      ? 'Simpan salinan penuh transaksi & limit budget untuk dipulihkan nanti'
      : 'Save a full backup of transactions & budgets for later restore';
  String get restoreJson => isId ? 'Pulihkan dari JSON' : 'Restore from JSON';
  String get restoreJsonSub => isId
      ? 'Impor file backup JSON dengan validasi skema otomatis'
      : 'Import a JSON backup file with automatic schema validation';
  String get demoDataTitle => isId ? 'Muat Data Contoh (Demo)' : 'Load Demo Dataset';
  String get demoDataSub => isId
      ? 'Isi transaksi 3 bulan & anggaran contoh untuk mencoba analitik'
      : 'Populate 3 months of sample transactions & budgets to explore analytics';
  String get resetDataTitle => isId ? 'Hapus Semua Data' : 'Reset All Data';
  String get resetDataSub => isId
      ? 'Kosongkan seluruh transaksi dan limit anggaran dari perangkat ini'
      : 'Erase all transactions and budget limits from this device';
  String get resetConfirmTitle =>
      isId ? 'Hapus semua data lokal?' : 'Erase all local data?';
  String get resetConfirmBody => isId
      ? 'Tindakan ini akan menghapus seluruh transaksi dan anggaran yang tersimpan. Pastikan Anda sudah membuat Backup JSON jika diperlukan.'
      : 'This permanently deletes all saved transactions and budgets. Export a JSON backup first if you need to keep them.';
  String get offlineBadge => isId
      ? '100% Offline-First · SQLite Lokal · Tanpa Server'
      : '100% Offline-First · Local SQLite · Zero Cloud Tracking';

  String categoryLabel(String key) {
    if (isId) return key;
    const enMap = {
      'Konsumsi': 'Food & Dining',
      'Transportasi': 'Transport',
      'Gaji': 'Salary',
      'Freelance': 'Freelance',
      'Tabungan': 'Savings',
      'Kesehatan': 'Health',
      'Tagihan': 'Bills & Utilities',
      'Hiburan': 'Entertainment',
      'Lain-lain': 'Other',
    };
    return enMap[key] ?? key;
  }
}
