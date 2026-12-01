abstract class BookingEngine {
  Future<String> createBooking(String userId, String providerId, DateTime slot);
  Future<void> cancelBooking(String bookingId);
}
