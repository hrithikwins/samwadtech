class ServiceOffering {
  final String id;
  final String serviceProfileId;
  final String title;
  final String description;
  final double? basePrice;
  final String? currency;
  final Duration estimatedDuration;
  final bool isDigital;

  const ServiceOffering({
    required this.id,
    required this.serviceProfileId,
    required this.title,
    required this.description,
    this.basePrice,
    this.currency,
    required this.estimatedDuration,
    this.isDigital = false,
  });
}
