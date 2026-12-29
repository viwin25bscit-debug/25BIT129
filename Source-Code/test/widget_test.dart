import 'package:flutter_test/flutter_test.dart';

import 'package:trevia/main.dart';
import 'package:trevia/services/storage_service.dart';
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

    await settingsController.load();
    await tripController.load();

    await tester.pumpWidget(
      TreviaApp(
        tripController: tripController,
        settingsController: settingsController,
        showSplash: false,
      ),
    );

    expect(find.text('Plan every trip offline'), findsOneWidget);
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
