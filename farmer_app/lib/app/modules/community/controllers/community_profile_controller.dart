import 'package:get/get.dart';
import 'package:dharma_kendra/domain/activity/entities/activity_entities.dart';
import 'package:dharma_kendra/domain/community/entities/community.dart';
import 'package:dharma_kendra/domain/community/entities/community_type.dart';
import 'package:dharma_kendra/domain/community/entities/membership_status.dart';

class CommunityProfileAggregate {
  final Community community;

  const CommunityProfileAggregate({required this.community});
}

class CommunityProfileController extends GetxController {
  final isLoading = false.obs;
  final membershipStatus = MembershipStatus.inactive.obs;
  final feedItems = <Activity>[].obs;
  final aggregate = Rxn<CommunityProfileAggregate>();

  @override
  void onInit() {
    super.onInit();
    aggregate.value = CommunityProfileAggregate(
      community: Community(
        id: Get.arguments?.toString() ?? 'study-circle',
        name: 'Bhagavad Gita Study Circle',
        description: 'A dedicated circle for deep study and contemplation.',
        type: CommunityType.studyCircle,
        metadata: const {},
        createdAt: DateTime.now(),
        purpose: 'Collective growth and study.',
        tradition: 'Vedic',
        values: const ['Seva', 'Sadhana', 'Satsang'],
      ),
    );
  }

  void joinCommunity() {
    membershipStatus.value = MembershipStatus.pending;
    Get.snackbar('Request Sent', 'Your community membership request is pending.');
  }
}
