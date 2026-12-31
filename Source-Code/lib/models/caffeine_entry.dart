class CaffeineEntry {
  const CaffeineEntry({
    required this.id,
    required this.name,
    required this.caffeineMg,
    required this.timestamp,
    this.category = 'Coffee',
    this.quantity = 1,
  });

  final String id;
  final String name;
  final int caffeineMg;
  final DateTime timestamp;
  final String category;
  final int quantity;

  CaffeineEntry copyWith({
    String? id,
    String? name,
    int? caffeineMg,
    DateTime? timestamp,
    String? category,
    int? quantity,
  }) {
    return CaffeineEntry(
      id: id ?? this.id,
      name: name ?? this.name,
      caffeineMg: caffeineMg ?? this.caffeineMg,
      timestamp: timestamp ?? this.timestamp,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'caffeineMg': caffeineMg,
      'timestamp': timestamp.toIso8601String(),
      'category': category,
      'quantity': quantity,
    };
  }

  static CaffeineEntry? fromJson(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final id = raw['id'];
    final name = raw['name'];
    final caffeineMg = raw['caffeineMg'];
    final timestampRaw = raw['timestamp'];
    if (id is! String ||
        name is! String ||
        caffeineMg is! int ||
        timestampRaw is! String) {
      return null;
    }
    final parsedTime = DateTime.tryParse(timestampRaw);
    if (parsedTime == null) {
      return null;
    }
    final categoryRaw = raw['category'];
    final quantityRaw = raw['quantity'];
    return CaffeineEntry(
      id: id,
      name: name,
      caffeineMg: caffeineMg,
      timestamp: parsedTime,
      category: categoryRaw is String && categoryRaw.isNotEmpty
          ? categoryRaw
          : 'Coffee',
      quantity: quantityRaw is int && quantityRaw > 0 ? quantityRaw : 1,
    );
  }
}
