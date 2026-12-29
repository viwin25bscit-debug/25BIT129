import 'package:material_ui/material_ui.dart';

import '../screens/community_screen.dart';
import '../screens/events_screen.dart';
import '../screens/home_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/trees_screen.dart';
import '../services/storage_service.dart';
import '../state/community_feed_controller.dart';
import '../state/events_controller.dart';
import '../state/favourites_controller.dart';
import '../state/plantation_records_controller.dart';
import '../state/planting_list_controller.dart';
import '../state/settings_controller.dart';
import '../state/trip_controller.dart';
import 'responsive_content.dart';

/// Root 5-tab Material 3 navigation shell: Home, Trees, Events, Community, Profile.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.storage,
    required this.tripController,
    required this.settingsController,
    required this.favouritesController,
    required this.plantingListController,
    required this.plantationRecordsController,
    required this.eventsController,
    required this.feedController,
  });

  final StorageService storage;
  final TripController tripController;
  final SettingsController settingsController;
  final FavouritesController favouritesController;
  final PlantingListController plantingListController;
  final PlantationRecordsController plantationRecordsController;
  final EventsController eventsController;
  final CommunityFeedController feedController;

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
        onNavigateToTrips: () => setState(() => _selectedIndex = 2),
      ),
      TreesScreen(
        favouritesController: widget.favouritesController,
        plantingListController: widget.plantingListController,
      ),
      EventsScreen(
        eventsController: widget.eventsController,
      ),
      CommunityScreen(
        feedController: widget.feedController,
      ),
      ProfileScreen(
        storage: widget.storage,
        settingsController: widget.settingsController,
        favouritesController: widget.favouritesController,
        plantingListController: widget.plantingListController,
        plantationRecordsController: widget.plantationRecordsController,
        eventsController: widget.eventsController,
        feedController: widget.feedController,
      ),
    ];

    return Scaffold(
      body: ResponsiveContent(
        maxWidth: 920,
        child: IndexedStack(
          index: _selectedIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: Semantics(
        label: 'Main navigation bar',
        child: NavigationBar(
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
            icon: Icon(Icons.park_outlined),
            selectedIcon: Icon(Icons.park),
            label: 'Trees',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event),
            label: 'Events',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Community',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        ),
      ),
    );
  }
}
