import '../../../domain/events/entities/event.dart';
import '../../../domain/events/entities/event_participation.dart';
import '../../../domain/events/entities/event_attendance.dart';
import '../../../domain/events/interfaces/event_repository_interfaces.dart';
import '../../../domain/events/value_objects/event_status.dart';
import '../../../domain/events/value_objects/event_capacity.dart';
import '../../../domain/events/value_objects/participant_role.dart';
import '../../../domain/events/value_objects/participation_status.dart';
import '../services/database_service.dart';

class EventRepositoryImpl implements EventRepository {
  final DatabaseService _db = DatabaseService.to;

  @override
  Future<Event?> getEvent(String id) async {
    final result = await _db.crudGet('events', queryParams: {'id': id});

    if (result.isEmpty) return null;
    final row = result.first;
    final col = row.toColumnMap();
    final catId = (col['category_id'] ?? row[3])?.toString();
    String? categoryName;
    if (catId != null && catId.isNotEmpty) {
      final catRes = await _db.crudGet('event_categories', queryParams: {'id': catId});
      if (catRes.isNotEmpty) {
        categoryName = (catRes.first.toColumnMap()['name'] ?? catRes.first[1])?.toString();
      }
    }
    return _mapRowToEvent(row, categoryName);
  }

  @override
  Future<List<Event>> getUpcomingEvents() async {
    final result = await _db.crudGet('events', queryParams: {'status': 'published'});
    final categories = await _db.crudGet('event_categories');
    final Map<String, String> catMap = {};
    for (final c in categories) {
      final col = c.toColumnMap();
      final id = (col['id'] ?? c[0]).toString();
      final name = (col['name'] ?? c[1]).toString();
      if (id.isNotEmpty) catMap[id] = name;
    }

    final now = DateTime.now();
    final events = <Event>[];
    for (final row in result) {
      final col = row.toColumnMap();
      final startStr = (col['start_time'] ?? row[5]).toString();
      final startTime = DateTime.tryParse(startStr);
      if (startTime != null && startTime.isAfter(now)) {
        final catId = (col['category_id'] ?? row[3])?.toString() ?? '';
        events.add(_mapRowToEvent(row, catMap[catId]));
      }
    }
    events.sort((a, b) => a.startTime.compareTo(b.startTime));
    return events;
  }

  Future<List<Event>> getEventsByCategory(String categoryName, {String? eventType}) async {
    final categories = await _db.crudGet('event_categories', queryParams: {'name': categoryName});
    if (categories.isEmpty) return [];
    final catId = (categories.first.toColumnMap()['id'] ?? categories.first[0]).toString();

    final params = <String, dynamic>{
      'status': 'published',
      'category_id': catId,
    };
    if (eventType != null) {
      params['event_type'] = eventType;
    }

    final result = await _db.crudGet('events', queryParams: params);
    final now = DateTime.now();
    final events = <Event>[];
    for (final row in result) {
      final col = row.toColumnMap();
      final startStr = (col['start_time'] ?? row[5]).toString();
      final startTime = DateTime.tryParse(startStr);
      if (startTime != null && startTime.isAfter(now)) {
        events.add(_mapRowToEvent(row, categoryName));
      }
    }
    events.sort((a, b) => a.startTime.compareTo(b.startTime));
    return events;
  }

  @override
  Future<List<Event>> getFestivals() => getEventsByCategory('Festival');

  @override
  Future<List<Event>> getYatras() => getEventsByCategory('Yatra');

  @override
  Future<List<Event>> getSatsangs({String? eventType}) =>
      getEventsByCategory('Satsang', eventType: eventType);

  @override
  Future<List<Event>> getRetreats() => getEventsByCategory('Retreat');

  @override
  Future<List<Event>> getMyRegistrations(String userId) async {
    final partResult = await _db.crudGet('event_participation', queryParams: {'user_id': userId});
    final activeParticipations = partResult.where((p) {
      final col = p.toColumnMap();
      final status = (col['status'] ?? p[3]).toString();
      return status != 'cancelled' && status != 'noShow';
    }).toList();

    if (activeParticipations.isEmpty) return [];

    final eventIds = activeParticipations.map((p) => (p.toColumnMap()['event_id'] ?? p[1]).toString()).toSet();
    final allEvents = await _db.crudGet('events');
    final categories = await _db.crudGet('event_categories');
    final Map<String, String> catMap = {};
    for (final c in categories) {
      final col = c.toColumnMap();
      final id = (col['id'] ?? c[0]).toString();
      final name = (col['name'] ?? c[1]).toString();
      if (id.isNotEmpty) catMap[id] = name;
    }

    final myEvents = <Event>[];
    for (final row in allEvents) {
      final col = row.toColumnMap();
      final id = (col['id'] ?? row[0]).toString();
      if (eventIds.contains(id)) {
        final catId = (col['category_id'] ?? row[3])?.toString() ?? '';
        myEvents.add(_mapRowToEvent(row, catMap[catId]));
      }
    }
    myEvents.sort((a, b) => a.startTime.compareTo(b.startTime));
    return myEvents;
  }

  @override
  Future<void> saveEvent(Event event) async {
    final existing = await _db.crudGet('events', queryParams: {'id': event.id});
    final data = {
      'category_id': int.tryParse(event.categoryId) ?? 0,
      'organization_id': event.organizationId,
      'title': event.title,
      'description': event.description,
      'start_time': event.startTime.toIso8601String(),
      'end_time': event.endTime?.toIso8601String(),
      'location_name': event.location,
      'status': event.status.name,
      'max_participants': event.capacity.registrationLimit ?? event.capacity.totalLimit,
      'banner_url': event.bannerUrl,
      'event_type': event.eventType,
      'meeting_url': event.meetingUrl,
      'timezone': event.timezone ?? 'Asia/Kolkata',
      'is_free': event.isFree,
      'price_amount': event.priceAmount,
      'currency': event.currency ?? 'INR',
      'metadata': event.metadata,
    };
    if (existing.isNotEmpty) {
      await _db.crudUpdate('events', event.id, data);
    } else {
      await _db.crudCreate('events', data);
    }
  }

  Event _mapRowToEvent(DbRow row, [String? categoryName]) {
    final col = row.toColumnMap();
    final rawFree = col['is_free'] ?? row[14];
    final rawMax = col['max_participants'] ?? row[9];
    final rawPrice = col['price_amount'] ?? row[15];
    final rawMeta = col['metadata'] ?? row[18];
    final startTimeStr = (col['start_time'] ?? row[5]).toString();
    final endTimeStr = (col['end_time'] ?? row[6])?.toString();

    return Event(
      id: (col['id'] ?? row[0]).toString(),
      title: (col['title'] ?? row[1]).toString(),
      description: (col['description'] ?? row[2]).toString(),
      categoryId: (col['category_id'] ?? row[3])?.toString() ?? '',
      organizationId: (col['organization_id'] ?? row[4]).toString(),
      startTime: DateTime.tryParse(startTimeStr) ?? DateTime.now(),
      endTime: endTimeStr != null ? DateTime.tryParse(endTimeStr) : null,
      location: (col['location_name'] ?? row[7])?.toString(),
      status: EventStatus.values.firstWhere(
        (e) => e.name.toLowerCase() == (col['status'] ?? row[8]).toString().toLowerCase(),
        orElse: () => EventStatus.published,
      ),
      capacity: EventCapacity(totalLimit: rawMax is int ? rawMax : int.tryParse(rawMax?.toString() ?? '')),
      bannerUrl: (col['banner_url'] ?? row[10])?.toString(),
      eventType: (col['event_type'] ?? row[11])?.toString(),
      meetingUrl: (col['meeting_url'] ?? row[12])?.toString(),
      timezone: (col['timezone'] ?? row[13])?.toString(),
      isFree: rawFree == true || rawFree?.toString().toLowerCase() == 'true',
      priceAmount: rawPrice != null ? double.tryParse(rawPrice.toString()) : null,
      currency: (col['currency'] ?? row[16])?.toString(),
      categoryName: categoryName ?? (col['category_name'] ?? row[17])?.toString(),
      metadata: rawMeta is Map<String, dynamic> ? rawMeta : {},
    );
  }
}

class EventParticipationRepositoryImpl implements EventParticipationRepository {
  final DatabaseService _db = DatabaseService.to;

  @override
  Future<List<EventParticipation>> getEventParticipants(String eventId) async {
    final result = await _db.crudGet('event_participation', queryParams: {'event_id': eventId});
    return result.map(_mapRowToParticipation).toList();
  }

  @override
  Future<EventParticipation?> getParticipation(String eventId, String userId) async {
    final result = await _db.crudGet(
      'event_participation',
      queryParams: {'event_id': eventId, 'user_id': userId},
    );
    if (result.isEmpty) return null;
    return _mapRowToParticipation(result.first);
  }

  @override
  Future<void> saveParticipation(EventParticipation participation) async {
    final existing = await _db.crudGet('event_participation', queryParams: {
      'event_id': participation.eventId,
      'user_id': participation.userId,
    });
    final data = {
      'event_id': int.tryParse(participation.eventId) ?? participation.eventId,
      'user_id': int.tryParse(participation.userId) ?? participation.userId,
      'status': participation.status.name,
      'roles': participation.roles.map((r) => r.name).toList(),
      'metadata': {},
    };
    if (existing.isNotEmpty) {
      final id = existing.first.toColumnMap()['id'] ?? existing.first[0];
      await _db.crudUpdate('event_participation', (id ?? participation.eventId).toString(), data);
    } else {
      await _db.crudCreate('event_participation', data);
    }
  }

  EventParticipation _mapRowToParticipation(DbRow row) {
    final col = row.toColumnMap();
    final rawRoles = col['roles'] ?? row[4];
    final regAtStr = (col['registered_at'] ?? row[5]).toString();
    return EventParticipation(
      id: (col['id'] ?? row[0]).toString(),
      eventId: (col['event_id'] ?? row[1]).toString(),
      userId: (col['user_id'] ?? row[2]).toString(),
      status: ParticipationStatus.values.firstWhere(
        (e) => e.name == (col['status'] ?? row[3]),
        orElse: () => ParticipationStatus.registered,
      ),
      roles: (rawRoles is List ? rawRoles : [])
          .map((r) => ParticipantRole.values.firstWhere(
                (e) => e.name == r.toString(),
                orElse: () => ParticipantRole.attendee,
              ))
          .toList(),
      registeredAt: DateTime.tryParse(regAtStr) ?? DateTime.now(),
    );
  }
}

class AttendanceRepositoryImpl implements AttendanceRepository {
  final DatabaseService _db = DatabaseService.to;

  @override
  Future<List<EventAttendance>> getEventAttendance(String eventId) async {
    final result = await _db.crudGet('event_attendance', queryParams: {'event_id': eventId});
    return result.map(_mapRowToAttendance).toList();
  }

  @override
  Future<void> recordAttendance(EventAttendance attendance) async {
    await _db.crudCreate('event_attendance', {
      'event_id': int.tryParse(attendance.eventId) ?? attendance.eventId,
      'session_id': attendance.sessionId != null ? int.tryParse(attendance.sessionId!) : null,
      'user_id': int.tryParse(attendance.userId) ?? attendance.userId,
      'recorded_at': attendance.recordedAt.toIso8601String(),
      'verification_method': 'manual',
      'verified_by': attendance.verifiedBy != null ? int.tryParse(attendance.verifiedBy!) : null,
    });
  }

  EventAttendance _mapRowToAttendance(DbRow row) {
    final col = row.toColumnMap();
    final recAtStr = (col['recorded_at'] ?? row[4]).toString();
    return EventAttendance(
      id: (col['id'] ?? row[0]).toString(),
      eventId: (col['event_id'] ?? row[1]).toString(),
      sessionId: (col['session_id'] ?? row[2])?.toString(),
      userId: (col['user_id'] ?? row[3]).toString(),
      recordedAt: DateTime.tryParse(recAtStr) ?? DateTime.now(),
      verifiedBy: (col['verified_by'] ?? row[6])?.toString(),
    );
  }
}
