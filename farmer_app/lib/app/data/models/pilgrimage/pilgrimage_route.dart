enum RouteType { circuit, linear, thematic, community }

class PilgrimageRoute {
  final String id;
  final String name;
  final String description;
  final RouteType type;
  final List<String> checkpointIds;
  final String? organizationId; // References existing trust/org
  final bool isConfigurable;
  final Map<String, dynamic> metadata;

  PilgrimageRoute({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    this.checkpointIds = const [],
    this.organizationId,
    this.isConfigurable = false,
    this.metadata = const {},
  });

  factory PilgrimageRoute.fromMap(Map<String, dynamic> map) {
    return PilgrimageRoute(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      type: RouteType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => RouteType.thematic,
      ),
      checkpointIds: (map['checkpoint_ids'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      organizationId: map['organization_id']?.toString(),
      isConfigurable: map['is_configurable'] == true,
      metadata: map['metadata'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'type': type.name,
        'checkpoint_ids': checkpointIds,
        'organization_id': organizationId,
        'is_configurable': isConfigurable,
        'metadata': metadata,
      };
}
