import 'package:dharma_kendra/domain/pilgrimage/value_objects/pilgrimage_enums.dart';

class PilgrimageRoute {
  final String routeId;
  final String name;
  final String? description;
  final RouteType routeType;
  final String? organizationId;
  final bool isConfigurable;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;
  final DateTime updatedAt;

  PilgrimageRoute({
    required this.routeId,
    required this.name,
    this.description,
    required this.routeType,
    this.organizationId,
    this.isConfigurable = false,
    this.metadata = const {},
    required this.createdAt,
    required this.updatedAt,
  });
}
