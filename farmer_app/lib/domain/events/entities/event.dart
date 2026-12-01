import '../value_objects/event_status.dart';
import '../value_objects/event_capacity.dart';

class Event {
  final String id;
  final String title;
  final String description;
  final String categoryId;
  final String organizationId;
  final DateTime startTime;
  final DateTime? endTime;
  final String? location;
  final String? virtualLink;
  final EventStatus status;
  final EventCapacity capacity;
  final String? bannerUrl;
  final String? eventType;
  final String? meetingUrl;
  final String? timezone;
  final bool isFree;
  final double? priceAmount;
  final String? currency;
  final String? categoryName;
  final Map<String, dynamic> metadata;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.organizationId,
    required this.startTime,
    this.endTime,
    this.location,
    this.virtualLink,
    required this.status,
    required this.capacity,
    this.bannerUrl,
    this.eventType,
    this.meetingUrl,
    this.timezone,
    this.isFree = true,
    this.priceAmount,
    this.currency,
    this.categoryName,
    this.metadata = const {},
  });
}
