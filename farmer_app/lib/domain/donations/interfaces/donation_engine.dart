abstract class DonationEngine {
  Future<String> initiateDonation(String userId, String targetEntityId, double amount);
  Future<List<String>> getUserHistory(String userId);
}
