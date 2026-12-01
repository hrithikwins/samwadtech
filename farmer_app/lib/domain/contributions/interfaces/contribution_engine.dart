abstract class ContributionEngine {
  Future<String> submitProposal(String userId, String targetEntityId, Map<String, dynamic> data);
  Future<void> voteOnProposal(String userId, String contributionId, bool isUpvote);
}
