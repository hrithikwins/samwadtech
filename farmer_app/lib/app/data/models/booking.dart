enum BookingType {
  astrology,
  puja,
  ritual,
  yoga,
  ayurveda,
  course,
  workshop,
  retreat,
  accommodation,
  pilgrimage,
  event,
  spiritualGuidance,
}

enum BookingStatus {
  pending,
  confirmed,
  cancelled,
  rescheduled,
  completed,
  noShow,
}

enum BookableEntityType {
  serviceProvider,
  organization,
  event,
  learningProgram,
  pilgrimage,
  communityProgram,
}

class BookableEntity {
  final String id;
  final BookableEntityType type;
  final String name;

  BookableEntity({
    required this.id,
    required this.type,
    required this.name,
  });
}

class Booking {
  final String id;
  final String userId;
  final BookingType type;
  final BookableEntity entity;
  final List<BookingItem> items;
  final BookingStatus status;
  final DateTime createdAt;
  final BookingSchedule? schedule;
  final BookingConfirmation? confirmation;
  final BookingCompletion? completion;

  Booking({
    required this.id,
    required this.userId,
    required this.type,
    required this.entity,
    required this.items,
    required this.status,
    required this.createdAt,
    this.schedule,
    this.confirmation,
    this.completion,
  });
}

class BookingItem {
  final String id;
  final String title;
  final String description;
  final double quantity;
  final String? unit;

  BookingItem({
    required this.id,
    required this.title,
    required this.description,
    this.quantity = 1.0,
    this.unit,
  });
}

class BookingParticipant {
  final String id;
  final String? userId;
  final String name;
  final Map<String, dynamic>? metadata;

  BookingParticipant({
    required this.id,
    this.userId,
    required this.name,
    this.metadata,
  });
}

class BookingSchedule {
  final DateTime startTime;
  final DateTime? endTime;
  final String? timeZone;

  BookingSchedule({
    required this.startTime,
    this.endTime,
    this.timeZone,
  });
}

class BookingConfirmation {
  final String confirmationCode;
  final DateTime confirmedAt;
  final String? confirmedBy;

  BookingConfirmation({
    required this.confirmationCode,
    required this.confirmedAt,
    this.confirmedBy,
  });
}

class BookingCompletion {
  final DateTime completedAt;
  final String? notes;
  final Map<String, dynamic>? outcomeMetadata;

  BookingCompletion({
    required this.completedAt,
    this.notes,
    this.outcomeMetadata,
  });
}

// Appointment Framework
class Appointment {
  final String bookingId;
  final String providerId;
  final AvailabilitySlot slot;

  Appointment({
    required this.bookingId,
    required this.providerId,
    required this.slot,
  });
}

class AvailabilitySlot {
  final String id;
  final DateTime start;
  final DateTime end;
  final bool isBooked;

  AvailabilitySlot({
    required this.id,
    required this.start,
    required this.end,
    this.isBooked = false,
  });
}

class TimeWindow {
  final DateTime start;
  final DateTime end;
  final List<DayOfWeek> daysOfWeek;

  TimeWindow({
    required this.start,
    required this.end,
    required this.daysOfWeek,
  });
}

enum DayOfWeek { monday, tuesday, wednesday, thursday, friday, saturday, sunday }

class ScheduleRule {
  final String id;
  final String entityId;
  final TimeWindow window;
  final Duration slotDuration;
  final Duration? bufferDuration;

  ScheduleRule({
    required this.id,
    required this.entityId,
    required this.window,
    required this.slotDuration,
    this.bufferDuration,
  });
}

// Capacity Framework
class Capacity {
  final int total;
  final int allocated;
  final int waitlisted;

  Capacity({
    required this.total,
    this.allocated = 0,
    this.waitlisted = 0,
  });

  int get available => total - allocated;
}

class Availability {
  final bool isAvailable;
  final Capacity? capacity;
  final List<AvailabilitySlot>? slots;

  Availability({
    required this.isAvailable,
    this.capacity,
    this.slots,
  });
}

class SeatAllocation {
  final String id;
  final String bookingId;
  final String? seatIdentifier;

  SeatAllocation({
    required this.id,
    required this.bookingId,
    this.seatIdentifier,
  });
}

class Waitlist {
  final String id;
  final String entityId;
  final List<String> userIds;

  Waitlist({
    required this.id,
    required this.entityId,
    required this.userIds,
  });
}

// Cancellation Framework
class CancellationPolicy {
  final String id;
  final String description;
  final Duration? deadline;
  final String? refundPolicyReference;

  CancellationPolicy({
    required this.id,
    required this.description,
    this.deadline,
    this.refundPolicyReference,
  });
}

class RefundPolicyReference {
  final String id;
  final String policyType;

  RefundPolicyReference({
    required this.id,
    required this.policyType,
  });
}

class RescheduleRule {
  final bool allowed;
  final Duration? deadline;
  final int maxReschedules;

  RescheduleRule({
    this.allowed = true,
    this.deadline,
    this.maxReschedules = 1,
  });
}

class BookingModification {
  final String id;
  final String bookingId;
  final DateTime modifiedAt;
  final String reason;
  final Map<String, dynamic>? changes;

  BookingModification({
    required this.id,
    required this.bookingId,
    required this.modifiedAt,
    required this.reason,
    this.changes,
  });
}

// Attendance Framework
class AttendanceRecord {
  final String id;
  final String bookingId;
  final String participantId;
  final AttendanceStatus status;
  final DateTime? recordedAt;

  AttendanceRecord({
    required this.id,
    required this.bookingId,
    required this.participantId,
    required this.status,
    this.recordedAt,
  });
}

enum AttendanceStatus {
  absent,
  present,
  late,
  excused,
}

class CheckInRecord {
  final String id;
  final String bookingId;
  final String participantId;
  final DateTime checkInTime;
  final String? location;

  CheckInRecord({
    required this.id,
    required this.bookingId,
    required this.participantId,
    required this.checkInTime,
    this.location,
  });
}

class CompletionRecord {
  final String id;
  final String bookingId;
  final DateTime completedAt;
  final String? feedbackReference;

  CompletionRecord({
    required this.id,
    required this.bookingId,
    required this.completedAt,
    this.feedbackReference,
  });
}
