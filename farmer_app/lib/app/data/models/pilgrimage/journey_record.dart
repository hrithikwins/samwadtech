class JourneyRecord {
  final String id;
  final String journeyId;
  final String userId;
  final String? notes;
  final List<String> mediaUrls;
  final Map<String, dynamic> personalInsights;
  final DateTime createdAt;

  JourneyRecord({
    required this.id,
    required this.journeyId,
    required this.userId,
    this.notes,
    this.mediaUrls = const [],
    this.personalInsights = const {},
    required this.createdAt,
  });

  factory JourneyRecord.fromMap(Map<String, dynamic> map) {
    return JourneyRecord(
      id: map['id']?.toString() ?? '',
      journeyId: map['journey_id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? '',
      notes: map['notes']?.toString(),
      mediaUrls: (map['media_urls'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      personalInsights: map['personal_insights'] as Map<String, dynamic>? ?? {},
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'journey_id': journeyId,
        'user_id': userId,
        'notes': notes,
        'media_urls': mediaUrls,
        'personal_insights': personalInsights,
        'created_at': createdAt.toIso8601String(),
      };
}
