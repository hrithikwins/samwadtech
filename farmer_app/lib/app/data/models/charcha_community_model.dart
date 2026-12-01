class CharchaCommunityModel {
  final int id;
  final String name;
  final String slug;
  final String? description;
  final String? topic;
  final String? coverImageUrl;
  final String? bannerUrl;
  final bool isActive;
  final int memberCount;
  final String? myRole; // guest, member, mod, admin, or null

  CharchaCommunityModel({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.topic,
    this.coverImageUrl,
    this.bannerUrl,
    this.isActive = true,
    this.memberCount = 0,
    this.myRole,
  });

  bool get isMemberOrAbove => myRole == 'member' || myRole == 'mod' || myRole == 'admin';
  bool get isModOrAdmin => myRole == 'mod' || myRole == 'admin';
  bool get isGuest => myRole == 'guest';

  factory CharchaCommunityModel.fromJson(Map<String, dynamic> json) {
    return CharchaCommunityModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      description: json['description']?.toString(),
      topic: json['topic']?.toString(),
      coverImageUrl: json['cover_image_url']?.toString(),
      bannerUrl: json['banner_url']?.toString(),
      isActive: json['is_active'] == true,
      memberCount: json['member_count'] is int ? json['member_count'] : int.tryParse(json['member_count']?.toString() ?? '0') ?? 0,
      myRole: json['my_role']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'slug': slug,
    'description': description,
    'topic': topic,
    'cover_image_url': coverImageUrl,
    'banner_url': bannerUrl,
    'is_active': isActive,
    'member_count': memberCount,
    'my_role': myRole,
  };
}
