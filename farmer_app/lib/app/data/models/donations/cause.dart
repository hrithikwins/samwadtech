class DonationCause {
  final String id;
  final String organizationId;
  final String title;
  final String description;
  final String? categoryId;
  final bool isActive;

  DonationCause({
    required this.id,
    required this.organizationId,
    required this.title,
    required this.description,
    this.categoryId,
    this.isActive = true,
  });
}
