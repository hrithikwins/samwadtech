class PilgrimageCheckpoint {
  final String id;
  final String routeId;
  final String templeUid; // References existing mandir
  final int sequenceOrder;
  final bool isMandatory;
  final String? instructions;
  final Map<String, dynamic> metadata;

  PilgrimageCheckpoint({
    required this.id,
    required this.routeId,
    required this.templeUid,
    required this.sequenceOrder,
    this.isMandatory = true,
    this.instructions,
    this.metadata = const {},
  });

  factory PilgrimageCheckpoint.fromMap(Map<String, dynamic> map) {
    return PilgrimageCheckpoint(
      id: map['id']?.toString() ?? '',
      routeId: map['route_id']?.toString() ?? '',
      templeUid: map['temple_uid']?.toString() ?? '',
      sequenceOrder: int.tryParse(map['sequence_order']?.toString() ?? '0') ?? 0,
      isMandatory: map['is_mandatory'] != false,
      instructions: map['instructions']?.toString(),
      metadata: map['metadata'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'route_id': routeId,
        'temple_uid': templeUid,
        'sequence_order': sequenceOrder,
        'is_mandatory': isMandatory,
        'instructions': instructions,
        'metadata': metadata,
      };
}
