enum VisitType { casual, pilgrimage, event, seva }

enum VerificationStatus { pending, verified, rejected, partial }

enum VerificationMethod { gps, qr, organization, event, manual, community, official }

class TempleVisit {
  final String id;
  final String userId;
  final String templeUid; // References existing mandir
  final DateTime timestamp;
  final VisitType visitType;
  final VerificationStatus verificationStatus;
  final VerificationMethod? verificationMethod;
  final String? notes;
  final List<String> evidenceIds;
  final List<String> mediaReferences;
  final Map<String, dynamic> metadata;

  TempleVisit({
    required this.id,
    required this.userId,
    required this.templeUid,
    required this.timestamp,
    this.visitType = VisitType.casual,
    this.verificationStatus = VerificationStatus.pending,
    this.verificationMethod,
    this.notes,
    this.evidenceIds = const [],
    this.mediaReferences = const [],
    this.metadata = const {},
  });

  factory TempleVisit.fromMap(Map<String, dynamic> map) {
    return TempleVisit(
      id: map['id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? '',
      templeUid: map['temple_uid']?.toString() ?? '',
      timestamp: map['timestamp'] != null
          ? DateTime.tryParse(map['timestamp'].toString()) ?? DateTime.now()
          : DateTime.now(),
      visitType: VisitType.values.firstWhere(
        (e) => e.name == map['visit_type'],
        orElse: () => VisitType.casual,
      ),
      verificationStatus: VerificationStatus.values.firstWhere(
        (e) => e.name == map['verification_status'],
        orElse: () => VerificationStatus.pending,
      ),
      verificationMethod: map['verification_method'] != null
          ? VerificationMethod.values.firstWhere(
              (e) => e.name == map['verification_method'],
              orElse: () => VerificationMethod.manual,
            )
          : null,
      notes: map['notes']?.toString(),
      evidenceIds: (map['evidence_ids'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      mediaReferences: (map['media_references'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      metadata: map['metadata'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'temple_uid': templeUid,
        'timestamp': timestamp.toIso8601String(),
        'visit_type': visitType.name,
        'verification_status': verificationStatus.name,
        'verification_method': verificationMethod?.name,
        'notes': notes,
        'evidence_ids': evidenceIds,
        'media_references': mediaReferences,
        'metadata': metadata,
      };
}
