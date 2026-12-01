class CommunityChapter {
  final String id;
  final String parentCommunityId;
  final String name;
  final String region; // Global, National, Regional, City, Temple, Campus
  final String? location;

  CommunityChapter({
    required this.id,
    required this.parentCommunityId,
    required this.name,
    required this.region,
    this.location,
  });
}
