import 'package:budget_buddy/app.dart';
import 'package:budget_buddy/data/repositories/finance_repository.dart';
import 'package:budget_buddy/data/repositories/sqlite_finance_repository.dart';
import 'package:budget_buddy/data/repositories/web_finance_repository.dart';
import 'package:budget_buddy/state/budget_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final FinanceRepository repository =
      kIsWeb ? WebFinanceRepository() : SqliteFinanceRepository();

  final controller = BudgetController(repository);
  await controller.initialize();

  runApp(BudgetBuddyApp(controller: controller));
}
