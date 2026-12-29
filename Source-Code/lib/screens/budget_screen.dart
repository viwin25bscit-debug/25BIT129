import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../state/settings_controller.dart';
import '../state/trip_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/stat_tile.dart';

/// Budget & expense overview starter screen (expanded in M5).
class BudgetScreen extends StatelessWidget {
  const BudgetScreen({
    super.key,
    required this.tripController,
    required this.settingsController,
  });

  final TripController tripController;
  final SettingsController settingsController;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Budget')),
      body: ListenableBuilder(
        listenable: Listenable.merge([tripController, settingsController]),
        builder: (context, _) {
          final symbol = settingsController.currencySymbol;
          return ListView(
            padding: const EdgeInsets.all(AppTheme.screenPadding),
            children: [
              StatTile(
                label: 'Total Spent Across Trips',
                value: Formatters.currency(
                  tripController.totalSpent,
                  symbol: symbol,
                ),
                icon: Icons.account_balance_wallet_outlined,
              ),
              const SizedBox(height: AppTheme.sectionSpacing),
              const EmptyState(
                icon: Icons.pie_chart_outline,
                title: 'Expense breakdown coming in M5',
                message: 'Track expenses by trip and category here.',
              ),
            ],
          );
        },
      ),
    );
  }
}
