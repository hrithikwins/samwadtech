class ServiceCategory {
  final String id;
  final String name;
  final String description;

  const ServiceCategory({
    required this.id,
    required this.name,
    required this.description,
  });

  static const List<String> supportedCategories = [
    'Astrologer',
    'Pandit',
    'Purohit',
    'Yoga Teacher',
    'Ayurvedacharya',
    'Sanskrit Teacher',
    'Scholar',
    'Acharya',
    'Spiritual Counselor',
    'Retreat Leader',
    'Travel Organizer',
    'Pilgrimage Guide',
    'Meditation Teacher',
    'Vastu Consultant',
    'Community Mentor',
  ];
}
