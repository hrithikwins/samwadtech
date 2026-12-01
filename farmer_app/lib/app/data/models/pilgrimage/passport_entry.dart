enum EntryType { visit, pilgrimage, event, seva, learning, donation, achievement }

class PassportEntry {
  final String id;
  final String userId;
  final EntryType type;
  final String referenceId; // ID of the referenced entity (visit, journey, etc.)
  final DateTime timestamp;
  final String title;
  final String? description;
  final Map<String, dynamic> metadata;

  PassportEntry({
    required this.id,
    required this.userId,
    required this.type,
    required this.referenceId,
    required this.timestamp,
    required this.title,
    this.description,
    this.metadata = const {},
  });

  factory PassportEntry.fromMap(Map<String, dynamic> map) {
    return PassportEntry(
      id: map['id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? '',
      type: EntryType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => EntryType.visit,
      ),
      referenceId: map['reference_id']?.toString() ?? '',
      timestamp: map['timestamp'] != null
          ? DateTime.tryParse(map['timestamp'].toString()) ?? DateTime.now()
          : DateTime.now(),
      title: map['title']?.toString() ?? '',
      description: map['description']?.toString(),
      metadata: map['metadata'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'type': type.name,
        'reference_id': referenceId,
        'timestamp': timestamp.toIso8601String(),
        'title': title,
        'description': description,
        'metadata': metadata,
      };
}
