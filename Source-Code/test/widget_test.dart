import 'package:flutter_test/flutter_test.dart';

import 'package:trevia/main.dart';
import 'package:trevia/services/storage_service.dart';
import 'package:trevia/state/community_feed_controller.dart';
import 'package:trevia/state/events_controller.dart';
import 'package:trevia/state/favourites_controller.dart';
import 'package:trevia/state/plantation_records_controller.dart';
import 'package:trevia/state/planting_list_controller.dart';
import 'package:trevia/state/settings_controller.dart';
import 'package:trevia/state/trip_controller.dart';

void main() {
  testWidgets(
      'Onboarding explains TREVIA and opens 5-tab navigation shell on Skip', (
    WidgetTester tester,
  ) async {
    final storage = InMemoryStorageService();
    final settingsController = SettingsController(storage);
    final tripController = TripController(storage);
    final favouritesController = FavouritesController(storage);
    final plantingListController = PlantingListController(storage);
    final plantationRecordsController = PlantationRecordsController(storage);
    final eventsController = EventsController(storage);
    final feedController = CommunityFeedController(storage);

    await Future.wait([
      settingsController.load(),
      tripController.load(),
      favouritesController.load(),
      plantingListController.load(),
      plantationRecordsController.load(),
      eventsController.load(),
      feedController.load(),
    ]);

    await tester.pumpWidget(
      TreviaApp(
        storage: storage,
        tripController: tripController,
        settingsController: settingsController,
        favouritesController: favouritesController,
        plantingListController: plantingListController,
        plantationRecordsController: plantationRecordsController,
        eventsController: eventsController,
        feedController: feedController,
        showSplash: false,
      ),
    );

    expect(find.text('Track every planting drive'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Trees'), findsOneWidget);
    expect(find.text('Events'), findsOneWidget);
    expect(find.text('Community'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
