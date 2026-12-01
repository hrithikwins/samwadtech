class PilgrimageCheckpoint {
  final String checkpointId;
  final String routeId;
  final String templeUid;
  final int sequenceOrder;
  final bool isMandatory;
  final String? instructions;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;

  PilgrimageCheckpoint({
    required this.checkpointId,
    required this.routeId,
    required this.templeUid,
    required this.sequenceOrder,
    this.isMandatory = true,
    this.instructions,
    this.metadata = const {},
    required this.createdAt,
  });
}
