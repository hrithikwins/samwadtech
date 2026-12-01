class SearchIndex {
  final String id;
  final String name;
  final String description;
  final List<String> fields;
  final Map<String, String> configurations;
  final DateTime lastIndexedAt;

  const SearchIndex({
    required this.id,
    required this.name,
    required this.description,
    required this.fields,
    this.configurations = const {},
    required this.lastIndexedAt,
  });
}
