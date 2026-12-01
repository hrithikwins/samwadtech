class FestivalConfig {
  final String id;
  final String name;
  final String description;
  final String dateDescription; // e.g. "Full moon of Phalguna"
  final String categoryId;

  FestivalConfig({
    required this.id,
    required this.name,
    required this.description,
    required this.dateDescription,
    required this.categoryId,
  });
}

class FestivalFramework {
  static final List<FestivalConfig> majorFestivals = [
    FestivalConfig(
      id: 'fest-janmashtami',
      name: 'Janmashtami',
      description: 'The birth of Lord Krishna',
      dateDescription: 'Ashtami of Krishna Paksha',
      categoryId: 'festivals',
    ),
    FestivalConfig(
      id: 'fest-mahashivratri',
      name: 'Maha Shivaratri',
      description: 'The great night of Shiva',
      dateDescription: '13th night/14th day of Phalguna',
      categoryId: 'festivals',
    ),
    FestivalConfig(
      id: 'fest-holi',
      name: 'Holi',
      description: 'The festival of colors',
      dateDescription: 'Purnima of Phalguna',
      categoryId: 'festivals',
    ),
    FestivalConfig(
      id: 'fest-navratri',
      name: 'Navratri',
      description: 'Nine nights of the Goddess',
      dateDescription: 'Ashvin Shukla Paksha',
      categoryId: 'festivals',
    ),
    FestivalConfig(
      id: 'fest-diwali',
      name: 'Diwali',
      description: 'Festival of Lights',
      dateDescription: 'Amavasya of Kartika',
      categoryId: 'festivals',
    ),
  ];
}
