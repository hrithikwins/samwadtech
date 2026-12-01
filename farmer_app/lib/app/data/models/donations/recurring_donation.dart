enum RecurringSchedule {
  monthly,
  quarterly,
  yearly,
  custom,
}

class RecurringDonation {
  final String id;
  final String donorId;
  final String? organizationId;
  final String? causeId;
  final double amount;
  final RecurringSchedule schedule;
  final DateTime startDate;
  final DateTime? nextDonationDate;
  final String status; // active, paused, cancelled
  final int? totalOccurrences;
  final int currentOccurrences;

  RecurringDonation({
    required this.id,
    required this.donorId,
    this.organizationId,
    this.causeId,
    required this.amount,
    required this.schedule,
    required this.startDate,
    this.nextDonationDate,
    required this.status,
    this.totalOccurrences,
    this.currentOccurrences = 0,
  });
}

class RecurringCommitment {
  final String recurringDonationId;
  final double totalCommittedAmount;
  final DateTime commitmentDate;

  RecurringCommitment({
    required this.recurringDonationId,
    required this.totalCommittedAmount,
    required this.commitmentDate,
  });
}
