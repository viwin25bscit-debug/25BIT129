import 'package:flutter_test/flutter_test.dart';

import 'package:trevia/main.dart';
import 'package:trevia/services/storage_service.dart';
import 'package:trevia/state/settings_controller.dart';
import 'package:trevia/state/trip_controller.dart';

void main() {
  testWidgets('Trevia app shell renders all bottom navigation tabs', (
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
      ),
    );

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Trips'), findsOneWidget);
    expect(find.text('Budget'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
