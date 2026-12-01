import 'package:vector_math/vector_math_64.dart' hide Colors;

class HubEntity {
  final String nid;
  String owner;
  String prefab;
  String type; // avatar | media | object
  Vector3 position;
  Vector3 rotation;
  String? label;

  HubEntity({
    required this.nid,
    required this.owner,
    this.prefab = '',
    this.type = 'object',
    Vector3? position,
    Vector3? rotation,
    this.label,
  })  : position = position ?? Vector3(0, 0, 0),
        rotation = rotation ?? Vector3(0, 0, 0);

  factory HubEntity.fromNafCreate(Map<String, dynamic> data) {
    final nid = data['networkId'] as String? ?? '';
    final prefabName = data['prefabName'] as String? ?? '';
    final initialData = data['initialData'] as Map<String, dynamic>? ?? {};
    final comps = initialData['components'] as Map<String, dynamic>? ?? {};

    final posData = comps['position'] as Map<String, dynamic>? ?? {};
    final rotData = comps['rotation'] as Map<String, dynamic>? ?? {};

    final type = prefabName.contains('avatar')
        ? 'avatar'
        : (prefabName.contains('media') || prefabName.contains('video') || prefabName.contains('camera'))
            ? 'media'
            : 'object';

    return HubEntity(
      nid: nid,
      owner: initialData['owner'] as String? ?? '',
      prefab: prefabName,
      type: type,
      position: Vector3(
        (posData['x'] as num?)?.toDouble() ?? 0,
        (posData['y'] as num?)?.toDouble() ?? 0,
        (posData['z'] as num?)?.toDouble() ?? 0,
      ),
      rotation: Vector3(
        (rotData['x'] as num?)?.toDouble() ?? 0,
        (rotData['y'] as num?)?.toDouble() ?? 0,
        (rotData['z'] as num?)?.toDouble() ?? 0,
      ),
      label: initialData['label'] as String?,
    );
  }

  factory HubEntity.fromNafUpdate(Map<String, dynamic> data) {
    final nid = data['networkId'] as String? ?? '';
    final owner = data['owner'] as String? ?? '';
    final template = data['template'] as String? ?? '';
    final comps = data['components'] as Map<String, dynamic>? ?? {};

    final posData = comps['position'] as Map<String, dynamic>? ?? {};
    final rotData = comps['rotation'] as Map<String, dynamic>? ?? {};

    final type = template.contains('avatar')
        ? 'avatar'
        : (template.contains('media') || template.contains('video') || template.contains('camera'))
            ? 'media'
            : 'object';

    return HubEntity(
      nid: nid,
      owner: owner,
      prefab: template,
      type: type,
      position: Vector3(
        (posData['x'] as num?)?.toDouble() ?? 0,
        (posData['y'] as num?)?.toDouble() ?? 0,
        (posData['z'] as num?)?.toDouble() ?? 0,
      ),
      rotation: Vector3(
        (rotData['x'] as num?)?.toDouble() ?? 0,
        (rotData['y'] as num?)?.toDouble() ?? 0,
        (rotData['z'] as num?)?.toDouble() ?? 0,
      ),
    );
  }

  HubEntity copyWith({
    String? nid,
    String? owner,
    String? prefab,
    String? type,
    Vector3? position,
    Vector3? rotation,
    String? label,
  }) {
    return HubEntity(
      nid: nid ?? this.nid,
      owner: owner ?? this.owner,
      prefab: prefab ?? this.prefab,
      type: type ?? this.type,
      position: position ?? this.position,
      rotation: rotation ?? this.rotation,
      label: label ?? this.label,
    );
  }
}
