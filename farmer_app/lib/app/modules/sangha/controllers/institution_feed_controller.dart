import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../data/models/institution_post.dart';
import '../../../data/services/realtime_communication_service.dart';
import '../../auth/controllers/auth_controller.dart';

class InstitutionFeedController extends GetxController {
  final String institutionId;
  final String name;

  InstitutionFeedController({
    required this.institutionId,
    required this.name,
  });

  final RxBool isLoading = true.obs;
  final RxList<InstitutionPost> posts = <InstitutionPost>[].obs;
  final RxList<InstitutionWing> wings = <InstitutionWing>[].obs;
  final Rxn<InstitutionMembership> membership = Rxn<InstitutionMembership>();
  final RxString selectedFilter = 'all'.obs;
  final RxInt followerCount = 0.obs;

  final _storage = GetStorage();
  String get _storageKeyPrefix => 'institution_$institutionId';

  @override
  void onInit() {
    super.onInit();
    _loadFromStorage();
    fetchData();

    // Listen to real-time events from websocket channel
    ever(RealtimeCommunicationService.to.lastInstitutionEvent, (eventData) {
      if (eventData != null) {
        final map = Map<String, dynamic>.from(eventData);
        final event = map['event'] as String?;
        final payload = map['payload'] as Map<String, dynamic>?;
        if (event != null && payload != null) {
          _handleInstitutionSocketEvent(event, payload);
        }
      }
    });
  }

  void _loadFromStorage() {
    final cachedWings = _storage.read<List>('${_storageKeyPrefix}_wings');
    if (cachedWings != null) {
      wings.assignAll(cachedWings
          .map((e) => InstitutionWing.fromJson(Map<String, dynamic>.from(e)))
          .toList());
    }

    final cachedPosts = _storage.read<List>('${_storageKeyPrefix}_posts');
    if (cachedPosts != null) {
      posts.assignAll(cachedPosts
          .map((e) => InstitutionPost.fromJson(Map<String, dynamic>.from(e)))
          .toList());
    }

    final cachedFollowers = _storage.read<int>('${_storageKeyPrefix}_followers');
    if (cachedFollowers != null) {
      followerCount.value = cachedFollowers;
    }

    final cachedMembership = _storage.read<Map<String, dynamic>>('${_storageKeyPrefix}_membership');
    if (cachedMembership != null) {
      membership.value = InstitutionMembership.fromJson(cachedMembership);
    }
  }

  void _saveToStorage() {
    // Only storing the latest 20 posts to avoid huge storage
    final postsToSave = posts.take(20).map((p) => _postToJson(p)).toList();
    _storage.write('${_storageKeyPrefix}_posts', postsToSave);

    final wingsToSave = wings.map((w) => _wingToJson(w)).toList();
    _storage.write('${_storageKeyPrefix}_wings', wingsToSave);

    _storage.write('${_storageKeyPrefix}_followers', followerCount.value);

    if (membership.value != null) {
      _storage.write('${_storageKeyPrefix}_membership', _membershipToJson(membership.value!));
    } else {
      _storage.remove('${_storageKeyPrefix}_membership');
    }
  }

  Map<String, dynamic> _postToJson(InstitutionPost post) {
    return {
      'id': post.id,
      'institution_id': post.institutionId,
      'wing_id': post.wingId,
      'wing_name': post.wingName,
      'post_type': post.postType.toJsonString(),
      'title': post.title,
      'subtitle': post.subtitle,
      'metadata': post.metadata,
      'member_count': post.memberCount,
      'pinned': post.pinned,
      'created_by': post.createdBy,
      'created_at': post.createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> _wingToJson(InstitutionWing wing) {
    return {
      'id': wing.id,
      'institution_id': wing.institutionId,
      'wing_key': wing.wingKey,
      'name': wing.name,
      'is_active': wing.isActive,
    };
  }

  Map<String, dynamic> _membershipToJson(InstitutionMembership member) {
    return {
      'id': member.id,
      'institution_id': member.institutionId,
      'user_id': member.userId,
      'status': member.status,
      'enrolled_at': member.enrolledAt.toIso8601String(),
    };
  }

  Future<void> fetchData() async {
    isLoading.value = true;
    try {
      final auth = Get.find<AuthController>();
      final userId = auth.currentUserId;

      // 1. Fetch wings
      final wingsRes = await RealtimeCommunicationService.to.pushRequest(
        'institution:lobby',
        'get_institution_wings',
        {'institution_id': institutionId},
      );
      if (wingsRes['wings'] is List) {
        final list = (wingsRes['wings'] as List)
            .map((e) => InstitutionWing.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        wings.assignAll(list);
      }

      // 2. Fetch posts and follower count
      final postsRes = await RealtimeCommunicationService.to.pushRequest(
        'institution:lobby',
        'get_institution_posts',
        {'institution_id': institutionId},
      );
      if (postsRes['posts'] is List) {
        final list = (postsRes['posts'] as List)
            .map((e) => InstitutionPost.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        posts.assignAll(list);
      }
      if (postsRes['follower_count'] is int) {
        followerCount.value = postsRes['follower_count'];
      }

      // 3. Fetch membership
      final memberRes = await RealtimeCommunicationService.to.pushRequest(
        'institution:lobby',
        'get_institution_membership',
        {'institution_id': institutionId, 'user_id': userId},
      );
      if (memberRes['membership'] != null) {
        membership.value = InstitutionMembership.fromJson(
            Map<String, dynamic>.from(memberRes['membership']));
      } else {
        membership.value = null;
      }

      _saveToStorage();
    } catch (e) {
      debugPrint("[InstitutionFeedController] Error loading feed data: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> joinInstitution() async {
    try {
      final auth = Get.find<AuthController>();
      final userId = auth.currentUserId;

      final res = await RealtimeCommunicationService.to.pushRequest(
        'institution:lobby',
        'join_institution',
        {'institution_id': institutionId, 'user_id': userId},
      );

      if (res['success'] == true && res['membership'] != null) {
        membership.value = InstitutionMembership.fromJson(
            Map<String, dynamic>.from(res['membership']));
      }
    } catch (e) {
      debugPrint("[InstitutionFeedController] Error joining institution: $e");
    }
  }

  void _handleInstitutionSocketEvent(String event, Map<String, dynamic> payload) {
    if (event == 'new_institution_post') {
      final rawPost = payload['post'];
      if (rawPost != null) {
        final post = InstitutionPost.fromJson(Map<String, dynamic>.from(rawPost));
        if (post.institutionId == institutionId) {
          // Check duplicate
          final index = posts.indexWhere((p) => p.id == post.id);
          if (index != -1) {
            posts[index] = post;
          } else {
            // Keep pinned posts first, then sort by date
            posts.insert(0, post);
            posts.sort((a, b) {
              if (a.pinned && !b.pinned) return -1;
              if (!a.pinned && b.pinned) return 1;
              return b.createdAt.compareTo(a.createdAt);
            });
          }
        }
      }
    } else if (event == 'delete_institution_post') {
      final postId = payload['id']?.toString();
      if (postId != null) {
        posts.removeWhere((p) => p.id == postId);
      }
    } else if (event == 'membership_updated') {
      final rawMember = payload['membership'];
      if (rawMember != null) {
        final member = InstitutionMembership.fromJson(Map<String, dynamic>.from(rawMember));
        final auth = Get.find<AuthController>();
        if (member.institutionId == institutionId && member.userId.toString() == auth.currentUserId) {
          membership.value = member;
        }
      }
    }
  }

  List<InstitutionPost> get filteredPosts {
    if (selectedFilter.value == 'all') {
      return posts;
    }
    // chip filter keys: program, event, seva, poll, announcement
    return posts
        .where((post) => post.postType.name == selectedFilter.value)
        .toList();
  }

  bool get isEnrolled {
    return membership.value != null && membership.value!.status == 'active';
  }
}
