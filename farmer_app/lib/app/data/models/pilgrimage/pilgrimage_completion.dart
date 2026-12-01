class PilgrimageCompletion {
  final String journeyId;
  final String userId;
  final String routeId;
  final DateTime completionDate;
  final String? certificateId;
  final Map<String, dynamic> stats;

  PilgrimageCompletion({
    required this.journeyId,
    required this.userId,
    required this.routeId,
    required this.completionDate,
    this.certificateId,
    this.stats = const {},
  });

  factory PilgrimageCompletion.fromMap(Map<String, dynamic> map) {
    return PilgrimageCompletion(
      journeyId: map['journey_id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? '',
      routeId: map['route_id']?.toString() ?? '',
      completionDate: map['completion_date'] != null
          ? DateTime.tryParse(map['completion_date'].toString()) ?? DateTime.now()
          : DateTime.now(),
      certificateId: map['certificate_id']?.toString(),
      stats: map['stats'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toMap() => {
        'journey_id': journeyId,
        'user_id': userId,
        'route_id': routeId,
        'completion_date': completionDate.toIso8601String(),
        'certificate_id': certificateId,
        'stats': stats,
      };
}
