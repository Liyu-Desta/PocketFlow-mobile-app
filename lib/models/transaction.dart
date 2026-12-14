enum TxType { expense, income }

class Transaction {
  const Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.note = '',
  });

  final String id;
  final String title;
  final double amount;
  final TxType type;
  final String category;
  final DateTime date;
  final String note;

  bool get isExpense => type == TxType.expense;
  double get signedAmount => isExpense ? -amount : amount;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'amount': amount,
    'type': type.name,
    'category': category,
    'date': date.toIso8601String(),
    'note': note,
  };

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
    id: json['id'] as String,
    title: json['title'] as String? ?? '',
    amount: (json['amount'] as num).toDouble(),
    type: TxType.values.byName(json['type'] as String),
    category: json['category'] as String,
    date: DateTime.parse(json['date'] as String),
    note: json['note'] as String? ?? '',
  );
}
