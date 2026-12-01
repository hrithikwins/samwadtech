enum EvidenceType { image, video, document, signature, other }

class PilgrimageEvidence {
  final String id;
  final String visitId;
  final EvidenceType type;
  final String storageUrl;
  final DateTime capturedAt;
  final Map<String, dynamic> metadata;

  PilgrimageEvidence({
    required this.id,
    required this.visitId,
    required this.type,
    required this.storageUrl,
    required this.capturedAt,
    this.metadata = const {},
  });

  factory PilgrimageEvidence.fromMap(Map<String, dynamic> map) {
    return PilgrimageEvidence(
      id: map['id']?.toString() ?? '',
      visitId: map['visit_id']?.toString() ?? '',
      type: EvidenceType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => EvidenceType.other,
      ),
      storageUrl: map['storage_url']?.toString() ?? '',
      capturedAt: map['captured_at'] != null
          ? DateTime.tryParse(map['captured_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      metadata: map['metadata'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'visit_id': visitId,
        'type': type.name,
        'storage_url': storageUrl,
        'captured_at': capturedAt.toIso8601String(),
        'metadata': metadata,
      };
}
