import 'expense_item.dart';
import 'itinerary_item.dart';
import 'packing_item.dart';

class Trip {
  const Trip({
    required this.id,
    required this.title,
    required this.destination,
    required this.startDate,
    required this.endDate,
    this.budget = 0,
    this.colorIndex = 0,
    this.notes = '',
    this.itinerary = const [],
    this.packingItems = const [],
    this.expenses = const [],
  });

  final String id;
  final String title;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;
  final int colorIndex;
  final String notes;
  final List<ItineraryItem> itinerary;
  final List<PackingItem> packingItems;
  final List<ExpenseItem> expenses;

  int get durationDays {
    final days = endDate.difference(startDate).inDays + 1;
    return days < 1 ? 1 : days;
  }

  double get totalSpent =>
      expenses.fold(0, (sum, item) => sum + item.amount);

  double get remainingBudget => budget - totalSpent;

  int get packedCount => packingItems.where((item) => item.isPacked).length;

  double get packingProgress =>
      packingItems.isEmpty ? 0 : packedCount / packingItems.length;

  bool isPast({DateTime? now}) {
    final today = _dateOnly(now ?? DateTime.now());
    return today.isAfter(_dateOnly(endDate));
  }

  bool isUpcoming({DateTime? now}) => !isPast(now: now);

  Trip copyWith({
    String? id,
    String? title,
    String? destination,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
    int? colorIndex,
    String? notes,
    List<ItineraryItem>? itinerary,
    List<PackingItem>? packingItems,
    List<ExpenseItem>? expenses,
  }) {
    return Trip(
      id: id ?? this.id,
      title: title ?? this.title,
      destination: destination ?? this.destination,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      budget: budget ?? this.budget,
      colorIndex: colorIndex ?? this.colorIndex,
      notes: notes ?? this.notes,
      itinerary: itinerary ?? this.itinerary,
      packingItems: packingItems ?? this.packingItems,
      expenses: expenses ?? this.expenses,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'destination': destination,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'budget': budget,
        'colorIndex': colorIndex,
        'notes': notes,
        'itinerary': itinerary.map((item) => item.toJson()).toList(),
        'packingItems': packingItems.map((item) => item.toJson()).toList(),
        'expenses': expenses.map((item) => item.toJson()).toList(),
      };

  factory Trip.fromJson(Map<String, dynamic> json) {
    final start =
        DateTime.tryParse(json['startDate'] as String? ?? '') ?? DateTime.now();
    final end = DateTime.tryParse(json['endDate'] as String? ?? '') ?? start;

    return Trip(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      destination: json['destination'] as String? ?? '',
      startDate: start,
      endDate: end.isBefore(start) ? start : end,
      budget: (json['budget'] as num?)?.toDouble() ?? 0,
      colorIndex: json['colorIndex'] as int? ?? 0,
      notes: json['notes'] as String? ?? '',
      itinerary: (json['itinerary'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ItineraryItem.fromJson)
          .toList(),
      packingItems: (json['packingItems'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(PackingItem.fromJson)
          .toList(),
      expenses: (json['expenses'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ExpenseItem.fromJson)
          .toList(),
    );
  }

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);
}
