import 'package:dharma_kendra/domain/community/entities/membership_status.dart';

class CommunityMembership {
  final String id;
  final String userId;
  final String communityId;
  final MembershipStatus status;
  final DateTime updatedAt;

  CommunityMembership({
    required this.id,
    required this.userId,
    required this.communityId,
    required this.status,
    required this.updatedAt,
  });
}
