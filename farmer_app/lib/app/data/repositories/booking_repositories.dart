import '../models/booking.dart';

abstract class BookingRepository {
  Future<Booking?> getBookingById(String id);
  Future<List<Booking>> getBookingsByUserId(String userId);
  Future<List<Booking>> getBookingsByEntityId(String entityId);
  Future<void> createBooking(Booking booking);
  Future<void> updateBookingStatus(String bookingId, BookingStatus status);
  Future<void> confirmBooking(String bookingId, BookingConfirmation confirmation);
  Future<void> cancelBooking(String bookingId, String reason);
}

abstract class AppointmentRepository {
  Future<Appointment?> getAppointmentByBookingId(String bookingId);
  Future<List<Appointment>> getAppointmentsByProviderId(String providerId);
  Future<void> createAppointment(Appointment appointment);
  Future<void> rescheduleAppointment(String bookingId, AvailabilitySlot newSlot);
}

abstract class AvailabilityRepository {
  Future<Availability> getAvailability(String entityId, DateTime start, DateTime end);
  Future<List<AvailabilitySlot>> getAvailabilitySlots(String entityId, DateTime start, DateTime end);
  Future<void> updateAvailability(String entityId, List<AvailabilitySlot> slots);
}

abstract class AttendanceRepository {
  Future<AttendanceRecord?> getAttendanceRecord(String bookingId, String participantId);
  Future<List<AttendanceRecord>> getAttendanceForBooking(String bookingId);
  Future<void> recordAttendance(AttendanceRecord record);
  Future<void> recordCheckIn(CheckInRecord record);
}

abstract class BookingScheduleRepository {
  Future<List<ScheduleRule>> getScheduleRules(String entityId);
  Future<void> createScheduleRule(ScheduleRule rule);
  Future<void> deleteScheduleRule(String ruleId);
}
