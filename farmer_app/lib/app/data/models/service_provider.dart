enum ProviderType { pandit, astrologer }

class ServiceProvider {
  final String id;
  final String name;
  final ProviderType type;
  final String expertise;
  final double rating;
  final String imageUrl;
  final String sampradaya;

  ServiceProvider({
    required this.id,
    required this.name,
    required this.type,
    required this.expertise,
    required this.rating,
    required this.imageUrl,
    this.sampradaya = '',
  });
}
