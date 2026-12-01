class Badge {
  final String id;
  final String achievementId;
  final String imageUrl;
  final String tier; // BRONZE, SILVER, GOLD

  Badge({
    required this.id,
    required this.achievementId,
    required this.imageUrl,
    required this.tier,
  });
}
