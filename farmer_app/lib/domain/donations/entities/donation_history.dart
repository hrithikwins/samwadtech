class DonationHistory {
  final String id;
  final String userId;
  final String targetEntityId;
  final double amount;
  final DateTime donatedAt;
  final String currency;

  DonationHistory({
    required this.id,
    required this.userId,
    required this.targetEntityId,
    required this.amount,
    required this.donatedAt,
    this.currency = 'INR',
  });
}
