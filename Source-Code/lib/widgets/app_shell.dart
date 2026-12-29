import 'package:material_ui/material_ui.dart';

import '../screens/budget_screen.dart';
import '../screens/home_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/trips_screen.dart';
import '../state/settings_controller.dart';
import '../state/trip_controller.dart';

/// Root 4-tab Material 3 navigation shell for Trevia.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.tripController,
    required this.settingsController,
  });

  final TripController tripController;
  final SettingsController settingsController;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        tripController: widget.tripController,
        settingsController: widget.settingsController,
        onNavigateToTrips: () => setState(() => _selectedIndex = 1),
      ),
      TripsScreen(
        tripController: widget.tripController,
        settingsController: widget.settingsController,
      ),
      BudgetScreen(
        tripController: widget.tripController,
        settingsController: widget.settingsController,
      ),
      SettingsScreen(
        tripController: widget.tripController,
        settingsController: widget.settingsController,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.luggage_outlined),
            selectedIcon: Icon(Icons.luggage),
            label: 'Trips',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Budget',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
