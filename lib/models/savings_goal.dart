class SavingsGoal {
  const SavingsGoal({required this.id, required this.name, required this.target, this.saved = 0});

  final String id;
  final String name;
  final double target;
  final double saved;

  double get progress => target <= 0 ? 0 : (saved / target).clamp(0, 1).toDouble();

  SavingsGoal copyWith({String? name, double? target, double? saved}) =>
      SavingsGoal(id: id, name: name ?? this.name, target: target ?? this.target, saved: saved ?? this.saved);

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'target': target, 'saved': saved};

  factory SavingsGoal.fromJson(Map<String, dynamic> json) => SavingsGoal(
    id: json['id'] as String,
    name: json['name'] as String,
    target: (json['target'] as num).toDouble(),
    saved: (json['saved'] as num? ?? 0).toDouble(),
  );
}
