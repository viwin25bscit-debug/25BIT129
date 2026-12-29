enum ExpenseCategory {
  stay('Stay'),
  food('Food'),
  transport('Transport'),
  activities('Activities'),
  shopping('Shopping'),
  other('Other');

  const ExpenseCategory(this.label);
  final String label;

  static ExpenseCategory fromName(String? name) {
    return ExpenseCategory.values.firstWhere(
      (value) => value.name == name,
      orElse: () => ExpenseCategory.other,
    );
  }
}

class ExpenseItem {
  const ExpenseItem({
    required this.id,
    required this.title,
    required this.amount,
    this.category = ExpenseCategory.other,
    required this.date,
  });

  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;

  ExpenseItem copyWith({
    String? id,
    String? title,
    double? amount,
    ExpenseCategory? category,
    DateTime? date,
  }) {
    return ExpenseItem(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'category': category.name,
        'date': date.toIso8601String(),
      };

  factory ExpenseItem.fromJson(Map<String, dynamic> json) {
    return ExpenseItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      category: ExpenseCategory.fromName(json['category'] as String?),
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
