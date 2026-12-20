/// One glass, bottle or custom amount of water the user logged.
///
/// Amounts are stored in millilitres; [loggedAt] is local time, like the meal
/// ledger, so day-range queries compare local ISO strings.
class WaterEntry {
  const WaterEntry({
    required this.id,
    required this.amountMl,
    required this.loggedAt,
    required this.updatedAt,
  });

  /// Smallest and largest amount one entry may hold.
  static const int minAmountMl = 1;
  static const int maxAmountMl = 5000;

  final String id;
  final int amountMl;
  final DateTime loggedAt;

  /// Last change; also the Health Connect record version, so an edit
  /// replaces the record written before.
  final DateTime updatedAt;

  static bool isValidAmount(num amountMl) =>
      amountMl.isFinite && amountMl >= minAmountMl && amountMl <= maxAmountMl;

  WaterEntry copyWith({
    int? amountMl,
    DateTime? loggedAt,
    DateTime? updatedAt,
  }) {
    return WaterEntry(
      id: id,
      amountMl: amountMl ?? this.amountMl,
      loggedAt: loggedAt ?? this.loggedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toRow() => {
    'id': id,
    'amount_ml': amountMl,
    'logged_at': loggedAt.toLocal().toIso8601String(),
    'updated_at': updatedAt.toLocal().toIso8601String(),
  };

  factory WaterEntry.fromRow(Map<String, Object?> row) {
    final loggedAt = DateTime.parse(row['logged_at']! as String);
    return WaterEntry(
      id: row['id']! as String,
      amountMl: (row['amount_ml']! as num).round(),
      loggedAt: loggedAt,
      updatedAt: DateTime.tryParse('${row['updated_at']}') ?? loggedAt,
    );
  }

  /// Export shape (camelCase, like the other JSON sections).
  Map<String, Object?> toJson() => {
    'id': id,
    'amountMl': amountMl,
    'loggedAt': loggedAt.toLocal().toIso8601String(),
    'updatedAt': updatedAt.toLocal().toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
      other is WaterEntry &&
      other.id == id &&
      other.amountMl == amountMl &&
      other.loggedAt == loggedAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(id, amountMl, loggedAt, updatedAt);
}
