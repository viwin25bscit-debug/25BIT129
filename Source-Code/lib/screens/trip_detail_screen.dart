import 'package:material_ui/material_ui.dart';

import '../models/trip.dart';
import 'itinerary_view.dart';
import 'packing_view.dart';

/// Tabbed detail view starter for a selected trip (implemented in M3–M5).
class TripDetailScreen extends StatelessWidget {
  const TripDetailScreen({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(trip.title),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Itinerary'),
              Tab(text: 'Packing'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ItineraryView(trip: trip),
            PackingView(trip: trip),
          ],
        ),
      ),
    );
  }
}
