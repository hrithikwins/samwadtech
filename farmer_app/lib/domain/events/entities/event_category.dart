class EventCategory {
  final String id;
  final String name;
  final String? description;
  final String? iconName;
  final String? colorHex;
  final int sortOrder;

  EventCategory({
    required this.id,
    required this.name,
    this.description,
    this.iconName,
    this.colorHex,
    this.sortOrder = 0,
  });
}
