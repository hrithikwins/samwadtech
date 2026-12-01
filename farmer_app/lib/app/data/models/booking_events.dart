import 'booking.dart';

abstract class BookingEvent {
  final String bookingId;
  final DateTime timestamp;

  BookingEvent({
    required this.bookingId,
    required this.timestamp,
  });
}

class BookingCreated extends BookingEvent {
  final Booking booking;

  BookingCreated({
    required super.bookingId,
    required super.timestamp,
    required this.booking,
  });
}

class BookingConfirmed extends BookingEvent {
  final String confirmationCode;

  BookingConfirmed({
    required super.bookingId,
    required super.timestamp,
    required this.confirmationCode,
  });
}

class BookingCancelled extends BookingEvent {
  final String reason;

  BookingCancelled({
    required super.bookingId,
    required super.timestamp,
    required this.reason,
  });
}

class BookingRescheduled extends BookingEvent {
  final DateTime oldStartTime;
  final DateTime newStartTime;

  BookingRescheduled({
    required super.bookingId,
    required super.timestamp,
    required this.oldStartTime,
    required this.newStartTime,
  });
}

class BookingCompleted extends BookingEvent {
  BookingCompleted({
    required super.bookingId,
    required super.timestamp,
  });
}

class AttendanceRecorded extends BookingEvent {
  final String participantId;
  final AttendanceStatus status;

  AttendanceRecorded({
    required super.bookingId,
    required super.timestamp,
    required this.participantId,
    required this.status,
  });
}

class CheckInCompleted extends BookingEvent {
  final String participantId;
  final DateTime checkInTime;

  CheckInCompleted({
    required super.bookingId,
    required super.timestamp,
    required this.participantId,
    required this.checkInTime,
  });
}
