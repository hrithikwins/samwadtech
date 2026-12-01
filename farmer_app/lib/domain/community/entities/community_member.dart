import 'package:dharma_kendra/domain/community/entities/community_role.dart';

class CommunityMember {
  final String userId;
  final String communityId;
  final CommunityRole role;
  final DateTime joinedAt;
  final bool isActive;

  CommunityMember({
    required this.userId,
    required this.communityId,
    required this.role,
    required this.joinedAt,
    this.isActive = true,
  });
}
