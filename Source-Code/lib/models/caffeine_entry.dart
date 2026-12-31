class CaffeineEntry {
  const CaffeineEntry({
    required this.id,
    required this.name,
    required this.caffeineMg,
    required this.timestamp,
  });

  final String id;
  final String name;
  final int caffeineMg;
  final DateTime timestamp;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'caffeineMg': caffeineMg,
      'timestamp': timestamp.toIso8601String(),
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
    return CaffeineEntry(
      id: id,
      name: name,
      caffeineMg: caffeineMg,
      timestamp: parsedTime,
    );
  }
}
