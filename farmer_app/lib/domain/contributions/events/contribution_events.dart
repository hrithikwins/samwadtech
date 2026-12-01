abstract class ContributionEvent {
  final DateTime occurredAt;
  ContributionEvent() : occurredAt = DateTime.now();
}

class ContributionApproved extends ContributionEvent {
  final String contributionId;
  final String targetEntityId;
  final String approvedByUserId;

  ContributionApproved({
    required this.contributionId,
    required this.targetEntityId,
    required this.approvedByUserId,
  });
}
