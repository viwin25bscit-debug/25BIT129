import '../../models/expense_item.dart';
import '../../models/itinerary_item.dart';
import '../../models/packing_item.dart';
import '../../models/trip.dart';

/// Curated initial trip data loaded on first launch or after reset.
class SampleData {
  SampleData._();

  static List<Trip> initialTrips({DateTime? referenceDate}) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return [
      Trip(
        id: 'trip-kyoto',
        title: 'Kyoto Autumn Escape',
        destination: 'Kyoto, Japan',
        startDate: today.add(const Duration(days: 14)),
        endDate: today.add(const Duration(days: 19)),
        budget: 2400,
        colorIndex: 0,
        notes: 'Reserve temple passes early and pack comfortable walking shoes.',
        itinerary: [
          ItineraryItem(
            id: 'it-1',
            dayIndex: 1,
            time: '09:30',
            title: 'Arrive & check into ryokan',
            location: 'Higashiyama',
            category: ActivityCategory.stay,
            isDone: true,
          ),
          ItineraryItem(
            id: 'it-2',
            dayIndex: 1,
            time: '13:00',
            title: 'Lunch at Nishiki Market',
            location: 'Nakagyo Ward',
            category: ActivityCategory.food,
          ),
          ItineraryItem(
            id: 'it-3',
            dayIndex: 2,
            time: '08:00',
            title: 'Walk through Fushimi Inari',
            location: 'Fushimi Ward',
            category: ActivityCategory.sightseeing,
          ),
        ],
        packingItems: [
          PackingItem(
            id: 'pk-1',
            name: 'Passport & travel insurance',
            category: PackingCategory.essentials,
            isPacked: true,
          ),
          PackingItem(
            id: 'pk-2',
            name: 'Light rain jacket',
            category: PackingCategory.clothing,
            isPacked: true,
          ),
          PackingItem(
            id: 'pk-3',
            name: 'Universal power adapter',
            category: PackingCategory.electronics,
          ),
          PackingItem(
            id: 'pk-4',
            name: 'Walking shoes',
            category: PackingCategory.clothing,
          ),
        ],
        expenses: [
          ExpenseItem(
            id: 'ex-1',
            title: 'Ryokan deposit',
            amount: 680,
            category: ExpenseCategory.stay,
            date: today.subtract(const Duration(days: 3)),
          ),
          ExpenseItem(
            id: 'ex-2',
            title: 'Rail pass',
            amount: 210,
            category: ExpenseCategory.transport,
            date: today.subtract(const Duration(days: 1)),
          ),
        ],
      ),
      Trip(
        id: 'trip-lisbon',
        title: 'Lisbon Long Weekend',
        destination: 'Lisbon, Portugal',
        startDate: today.add(const Duration(days: 48)),
        endDate: today.add(const Duration(days: 52)),
        budget: 1450,
        colorIndex: 1,
        notes: 'Explore Alfama viewpoints and take a day trip to Sintra.',
        packingItems: [
          PackingItem(
            id: 'pk-5',
            name: 'Sunglasses',
            category: PackingCategory.essentials,
          ),
        ],
      ),
    ];
  }
}
