import 'package:dharma_kendra/domain/community/entities/community_type.dart';

class Community {
  final String id;
  final String name;
  final String description;
  final CommunityType type;
  final String? organizationId;
  final String? parentCommunityId;
  final DateTime createdAt;
  final Map<String, dynamic> metadata;

  // Identity Fields
  final String purpose;
  final String? tradition;
  final List<String> focusAreas;
  final List<String> values;
  final List<String> journeyStages;

  Community({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    this.organizationId,
    this.parentCommunityId,
    required this.createdAt,
    this.metadata = const {},
    this.purpose = '',
    this.tradition,
    this.focusAreas = const [],
    this.values = const [],
    this.journeyStages = const ['Joined', 'Participated', 'Contributed', 'Led', 'Mentored', 'Founded'],
  });

  factory Community.fromMap(Map<String, dynamic> map) {
    return Community(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      type: CommunityType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => CommunityType.custom,
      ),
      organizationId: map['organization_id']?.toString(),
      parentCommunityId: map['parent_community_id']?.toString(),
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      metadata: map['metadata'] as Map<String, dynamic>? ?? {},
      purpose: map['purpose']?.toString() ?? '',
      tradition: map['tradition']?.toString(),
      focusAreas: (map['focus_areas'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      values: (map['values'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      journeyStages: (map['journey_stages'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
          ['Joined', 'Participated', 'Contributed', 'Led', 'Mentored', 'Founded'],
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'description': description,
    'type': type.name,
    'organization_id': organizationId,
    'parent_community_id': parentCommunityId,
    'created_at': createdAt.toIso8601String(),
    'metadata': metadata,
    'purpose': purpose,
    'tradition': tradition,
    'focus_areas': focusAreas,
    'values': values,
    'journey_stages': journeyStages,
  };
}
