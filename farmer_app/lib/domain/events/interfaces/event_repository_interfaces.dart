import '../entities/event.dart';
import '../entities/event_series.dart';
import '../entities/event_participation.dart';
import '../entities/event_attendance.dart';
import '../entities/event_certificate.dart';

abstract class EventRepository {
  Future<Event?> getEvent(String id);
  Future<List<Event>> getUpcomingEvents();
  Future<List<Event>> getFestivals();
  Future<List<Event>> getYatras();
  Future<List<Event>> getSatsangs({String? eventType});
  Future<List<Event>> getRetreats();
  Future<List<Event>> getMyRegistrations(String userId);
  Future<void> saveEvent(Event event);
}

abstract class EventSeriesRepository {
  Future<EventSeries?> getSeries(String id);
  Future<List<EventSeries>> getOrganizationSeries(String organizationId);
}

abstract class EventParticipationRepository {
  Future<List<EventParticipation>> getEventParticipants(String eventId);
  Future<EventParticipation?> getParticipation(String eventId, String userId);
  Future<void> saveParticipation(EventParticipation participation);
}

abstract class AttendanceRepository {
  Future<List<EventAttendance>> getEventAttendance(String eventId);
  Future<void> recordAttendance(EventAttendance attendance);
}

abstract class CertificateRepository {
  Future<List<EventCertificate>> getUserCertificates(String userId);
  Future<void> issueCertificate(EventCertificate certificate);
}
