import 'package:budget_buddy/core/theme/app_theme.dart';
import 'package:budget_buddy/state/budget_controller.dart';
import 'package:budget_buddy/ui/screens/home_shell.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class BudgetBuddyApp extends StatelessWidget {
  final BudgetController controller;

  const BudgetBuddyApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<BudgetController>.value(
      value: controller,
      child: Consumer<BudgetController>(
        builder: (context, c, _) {
          return MaterialApp(
            title: 'BudgetBuddy',
            debugShowCheckedModeBanner: false,
            themeMode: c.themeMode,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            home: const HomeShell(),
          );
        },
      ),
    );
  }
}
