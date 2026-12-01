import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../core/theme/dharma_typography.dart';
import '../../../data/services/api_service.dart';
import '../../../data/services/realtime_communication_service.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../core/constants/dharma_roles.dart';

class Message {
  final String id;
  final String body;
  final String senderId;
  final String senderName;
  final String timestamp;

  Message({
    required this.id,
    required this.body,
    required this.senderId,
    required this.senderName,
    required this.timestamp,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: (json['id'] ?? json['message_id'] ?? '').toString(),
      body: (json['body'] ?? json['content'] ?? '').toString(),
      senderId: (json['sender_id'] ?? json['user_id'] ?? '').toString(),
      senderName: (json['sender_name'] ?? '').toString(),
      timestamp: (json['timestamp'] ?? json['time_ago'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'body': body,
    'sender_id': senderId,
    'sender_name': senderName,
    'timestamp': timestamp,
  };
}

class Organisation {
  final String id;
  final String name;
  final String? avatar;
  final String? lastMessage;
  final String? timestamp;
  final String? description;

  Organisation({
    required this.id,
    required this.name,
    this.avatar,
    this.lastMessage,
    this.timestamp,
    this.description,
  });

  factory Organisation.fromJson(Map<String, dynamic> json) {
    return Organisation(
      id: (json['id'] ?? json['entity_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      avatar: json['avatar']?.toString(),
      lastMessage: json['latest_message']?.toString(),
      timestamp: json['time_ago']?.toString() ?? json['timestamp']?.toString(),
      description: json['description']?.toString() ?? json['address']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'avatar': avatar,
    'latest_message': lastMessage,
    'time_ago': timestamp,
    'description': description,
  };
}

class DharmaUser {
  final String id;
  final String name;
  final List<String> roles;
  final String? avatar;
  final int level;
  final int age;
  final bool isOnline;
  final int dharmaPoints;
  final String location;
  final String specialty;
  final double rating;
  final String availability;
  final String? lastMessage;
  final String? lastMessageTime;
  final String? lastSeen;

  DharmaUser({
    required this.id,
    required this.name,
    required this.roles,
    this.avatar,
    this.level = 0,
    this.age = 0,
    this.isOnline = false,
    this.dharmaPoints = 0,
    this.location = '',
    this.specialty = '',
    this.rating = 5.0,
    this.availability = 'Available',
    this.lastMessage,
    this.lastMessageTime,
    this.lastSeen,
  });

  factory DharmaUser.fromJson(Map<String, dynamic> json) {
    final dynamic rawRoles = json['roles'] ?? json['role'] ?? json['mode'] ?? '';
    List<String> rolesList = [];
    if (rawRoles is List) {
      rolesList = rawRoles.cast<String>();
    } else if (rawRoles is String) {
      rolesList = rawRoles.toLowerCase().split(',').map((e) => e.trim()).toList();
    }
    
    return DharmaUser(
      id: (json['id'] ?? json['entity_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      roles: rolesList,
      avatar: json['avatar']?.toString(),
      level: json['level'] is int ? json['level'] : (int.tryParse(json['level']?.toString() ?? '') ?? 0),
      age: json['age'] is int ? json['age'] : (int.tryParse(json['age']?.toString() ?? '') ?? 0),
      isOnline: json['is_online'] == true,
      dharmaPoints: json['dharma_points'] is int ? json['dharma_points'] : (int.tryParse(json['dharma_points']?.toString() ?? '') ?? 0),
      location: (json['location'] ?? json['address'] ?? '').toString(),
      specialty: (json['specialty'] ?? '').toString(),
      rating: json['rating'] is num ? (json['rating'] as num).toDouble() : (double.tryParse(json['rating']?.toString() ?? '') ?? 5.0),
      availability: (json['availability'] ?? 'Available').toString(),
      lastMessage: json['latest_message']?.toString(),
      lastMessageTime: json['time_ago']?.toString(),
      lastSeen: json['last_seen']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'roles': roles,
    'avatar': avatar,
    'level': level,
    'age': age,
    'is_online': isOnline,
    'dharma_points': dharmaPoints,
    'location': location,
    'specialty': specialty,
    'rating': rating,
    'availability': availability,
    'latest_message': lastMessage,
    'time_ago': lastMessageTime,
    'last_seen': lastSeen,
  };
}

class SanghaController extends GetxController {
  static SanghaController get to => Get.find<SanghaController>();

  final followedEntities = <Map<String, dynamic>>[].obs;
  final allOrganizations = <Map<String, dynamic>>[].obs;
  final allDharmaUsers = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;

  final selectedTab = 0.obs;
  final selectedRole = ''.obs;
  final searchQuery = ''.obs;

  final pendingRequestTargets = <String>{}.obs;
  final acceptedConnections = <String>{}.obs;

  final followedOrgIds = <String>[].obs;
  final recommendedOrganizations = <Map<String, dynamic>>[].obs;
  final recommendedPage = 1.obs;

  final pinnedEntityIds = <String>{}.obs;
  final archivedEntityIds = <String>{}.obs;
  final lockedEntityIds = <String>{}.obs;
  final blockedEntityIds = <String>{}.obs;
  final mutedEntityIds = <String>{}.obs;
  final showArchived = false.obs;

  // New Reactive Lists for the 5-Tab interface
  final inboxMessages = <Message>[].obs;
  final organisations = <Organisation>[].obs;
  final dharmaUsers = <DharmaUser>[].obs;

  // Channel subscriptions
  final phoenixChannels = <String, bool>{}.obs;

  // Current user data
  final currentUser = Rx<DharmaUser?>(null);
  final userLevel = 0.obs;
  final userAge = 0.obs;

  // Interacted lists for consultations and institution topics
  final consultedUsers = <Map<String, dynamic>>[].obs;
  final instTopicInteracted = <Map<String, dynamic>>[].obs;

  static const roles = [
    'All', 'Seeker', 'Devotee', 'Scholar', 'Volunteer', 'Priest', 'Artist', 'Musician', 'Teacher', 'Astrologer', 'Guide'
  ];

  @override
  void onInit() {
    super.onInit();
    final userId = _getUserId();
    final storage = GetStorage();

    final List<dynamic> storedIds = storage.read<List>('followed_org_ids_$userId') ?? [];
    followedOrgIds.value = storedIds.cast<String>();

    _loadPinnedIds(userId);
    _loadArchivedIds(userId);
    _loadLockedIds(userId);
    _loadBlockedIds(userId);
    _loadMutedIds(userId);

    // Load initial cached values for tabs from GetStorage
    _loadCachedData();

    // Setup ever reactivity triggers
    ever(organisations, (_) {
      storage.write('organisations', organisations.map((e) => e.toJson()).toList());
    });

    ever(dharmaUsers, (_) {
      storage.write('dharma_users', dharmaUsers.map((e) => e.toJson()).toList());
    });

    fetchFollowedEntities(force: true);
    fetchRecommendations();

    // Subscribe to discover:buddies for status updates
    try {
      RealtimeCommunicationService.to.joinChannel('discover:buddies');
    } catch (_) {}
  }

  void _loadCachedData() {
    final storage = GetStorage();
    final userId = _getUserId();

    // 1. Restore followed entities (for Chat Inbox tab: activeItems, pinnedItems, etc.)
    final listKey = 'chat_interacted_list_$userId';
    final List<dynamic> rawInbox = storage.read<List>(listKey) ?? [];
    final List<dynamic> rawTemples = storage.read<List>('followed_temples_$userId') ?? [];

    final Map<String, Map<String, dynamic>> combined = {};
    for (final item in rawInbox) {
      if (item is Map) {
        final id = (item['entity_id'] ?? item['id'] ?? '').toString();
        if (id.isNotEmpty) {
          final map = Map<String, dynamic>.from(item);
          // Migrate legacy 'Just now' or 'Followed' to empty or parseable timestamp
          final t = (map['timestamp'] ?? map['time_ago'] ?? '').toString();
          if (t == 'Just now' || t == 'Followed' || t == 'Now') {
            map['timestamp'] = map['created_at'] ?? map['updated_at'] ?? '';
            map['time_ago'] = map['created_at'] ?? map['updated_at'] ?? '';
          }
          combined[id] = map;
        }
      }
    }
    for (final item in rawTemples) {
      if (item is Map) {
        final id = (item['entity_id'] ?? item['id'] ?? '').toString();
        if (id.isNotEmpty && !combined.containsKey(id)) {
          final map = Map<String, dynamic>.from(item);
          final t = (map['timestamp'] ?? map['time_ago'] ?? '').toString();
          if (t == 'Just now' || t == 'Followed' || t == 'Now') {
            map['timestamp'] = map['created_at'] ?? map['updated_at'] ?? '';
            map['time_ago'] = map['created_at'] ?? map['updated_at'] ?? '';
          }
          combined[id] = map;
        }
      }
    }

    if (combined.isNotEmpty) {
      followedEntities.assignAll(combined.values.toList());
    }

    final List<dynamic> cachedInbox = storage.read<List>('inbox_messages') ?? [];
    inboxMessages.assignAll(cachedInbox.map((e) => Message.fromJson(Map<String, dynamic>.from(e))).toList());

    final List<dynamic> cachedOrgs = storage.read<List>('organisations') ?? [];
    organisations.assignAll(cachedOrgs.map((e) => Organisation.fromJson(Map<String, dynamic>.from(e))).toList());

    final List<dynamic> cachedUsers = storage.read<List>('dharma_users') ?? [];
    dharmaUsers.assignAll(cachedUsers.map((e) => DharmaUser.fromJson(Map<String, dynamic>.from(e))).toList());
  }

  // ── Persistence helpers ────────────────────────────────────

  void _loadPinnedIds(String uid) {
    final s = GetStorage().read<List>('pinned_ids_$uid') ?? [];
    pinnedEntityIds.assignAll(s.cast<String>());
  }

  void _savePinnedIds(String uid) {
    GetStorage().write('pinned_ids_$uid', pinnedEntityIds.toList());
  }

  void _loadArchivedIds(String uid) {
    final s = GetStorage().read<List>('archived_ids_$uid') ?? [];
    archivedEntityIds.assignAll(s.cast<String>());
  }

  void _saveArchivedIds(String uid) {
    GetStorage().write('archived_ids_$uid', archivedEntityIds.toList());
  }

  void _loadLockedIds(String uid) {
    final s = GetStorage().read<List>('locked_ids_$uid') ?? [];
    lockedEntityIds.assignAll(s.cast<String>());
  }

  void _saveLockedIds(String uid) {
    GetStorage().write('locked_ids_$uid', lockedEntityIds.toList());
  }

  void _loadBlockedIds(String uid) {
    final s = GetStorage().read<List>('blocked_ids_$uid') ?? [];
    blockedEntityIds.assignAll(s.cast<String>());
  }

  void _saveBlockedIds(String uid) {
    GetStorage().write('blocked_ids_$uid', blockedEntityIds.toList());
  }

  void _loadMutedIds(String uid) {
    final s = GetStorage().read<List>('muted_ids_$uid') ?? [];
    mutedEntityIds.assignAll(s.cast<String>());
  }

  void _saveMutedIds(String uid) {
    GetStorage().write('muted_ids_$uid', mutedEntityIds.toList());
  }

  // ── Actions ────────────────────────────────────────────────

  void togglePin(String entityId) {
    final uid = _getUserId();
    if (pinnedEntityIds.contains(entityId)) {
      pinnedEntityIds.remove(entityId);
    } else {
      pinnedEntityIds.add(entityId);
    }
    _savePinnedIds(uid);
    followedEntities.refresh();
  }

  void toggleArchive(String entityId) {
    final uid = _getUserId();
    if (archivedEntityIds.contains(entityId)) {
      archivedEntityIds.remove(entityId);
    } else {
      archivedEntityIds.add(entityId);
    }
    _saveArchivedIds(uid);
    followedEntities.refresh();
  }

  void toggleLock(String entityId) {
    final uid = _getUserId();
    if (lockedEntityIds.contains(entityId)) {
      lockedEntityIds.remove(entityId);
    } else {
      lockedEntityIds.add(entityId);
    }
    _saveLockedIds(uid);
    followedEntities.refresh();
  }

  void blockEntity(String entityId) {
    final uid = _getUserId();
    blockedEntityIds.add(entityId);
    _saveBlockedIds(uid);
    followedEntities.refresh();
  }

  void unblockEntity(String entityId) {
    final uid = _getUserId();
    blockedEntityIds.remove(entityId);
    _saveBlockedIds(uid);
    followedEntities.refresh();
  }

  void toggleMute(String entityId) {
    final uid = _getUserId();
    if (mutedEntityIds.contains(entityId)) {
      mutedEntityIds.remove(entityId);
    } else {
      mutedEntityIds.add(entityId);
    }
    _saveMutedIds(uid);
    followedEntities.refresh();
  }

  String entityId(Map<String, dynamic> e) =>
      e['entity_id']?.toString() ?? e['id']?.toString() ?? '';

  bool isPinned(Map<String, dynamic> e) => pinnedEntityIds.contains(entityId(e));
  bool isArchived(Map<String, dynamic> e) => archivedEntityIds.contains(entityId(e));
  bool isLocked(Map<String, dynamic> e) => lockedEntityIds.contains(entityId(e));
  bool isBlocked(Map<String, dynamic> e) => blockedEntityIds.contains(entityId(e));
  bool isMuted(Map<String, dynamic> e) => mutedEntityIds.contains(entityId(e));

  Future<void> fetchRecommendations() async {
    try {
      final recs = await ApiService.to.getRecommendedOrganizations(5, (recommendedPage.value - 1) * 5);
      recommendedOrganizations.value = recs;
    } catch (e) {
      Get.log("Error fetching recommended organizations: $e");
    }
  }

  bool isOrgFollowed(String orgId) {
    return followedOrgIds.contains(orgId);
  }

  Future<void> followInstitution(Map<String, dynamic> institutionData) async {
    final entityId = (institutionData['uid'] ?? institutionData['entity_id'] ?? institutionData['id'] ?? '').toString();
    if (entityId.isEmpty) return;

    final name = institutionData['name']?.toString() ?? 'Sacred Temple';
    final avatar = institutionData['imageUrl']?.toString() ?? institutionData['avatar']?.toString();
    final entityType = institutionData['type']?.toString() ?? institutionData['entity_type']?.toString() ?? 'temple';
    final description = institutionData['description']?.toString() ?? institutionData['address']?.toString();

    // 1. Followed Org IDs
    if (!followedOrgIds.contains(entityId)) {
      followedOrgIds.add(entityId);
    }

    // 2. Add to followedEntities for immediate display in the Chat Inbox tab (second bottom nav)
    final existingIdx = followedEntities.indexWhere((e) => (e['entity_id']?.toString() ?? e['id']?.toString()) == entityId);
    final entityMap = {
      'entity_id': entityId,
      'id': entityId,
      'entity_type': entityType,
      'name': name,
      'avatar': avatar,
      'imageUrl': avatar,
      'latest_message': 'Darshan & Live Updates',
      'time_ago': DateTime.now().toIso8601String(),
      'timestamp': DateTime.now().toIso8601String(),
      'description': description,
    };

    if (existingIdx >= 0) {
      followedEntities[existingIdx] = {...followedEntities[existingIdx], ...entityMap};
    } else {
      followedEntities.insert(0, entityMap);
    }
    followedEntities.refresh();

    // 3. Add to organisations list for the Organisations tab
    final orgIdx = organisations.indexWhere((o) => o.id == entityId);
    final orgObj = Organisation(
      id: entityId,
      name: name,
      avatar: avatar,
      lastMessage: 'Darshan & Live Updates',
      timestamp: DateTime.now().toIso8601String(),
      description: description,
    );
    if (orgIdx >= 0) {
      organisations[orgIdx] = orgObj;
    } else {
      organisations.insert(0, orgObj);
    }
    organisations.refresh();

    // 4. Save locally to GetStorage immediately
    final userId = _getUserId();
    final storage = GetStorage();
    final listKey = 'chat_interacted_list_$userId';
    await storage.write('followed_org_ids_$userId', followedOrgIds.toList());
    await storage.write(listKey, followedEntities.toList());
    final templesList = followedEntities.where((e) => e['entity_type'] == 'temple' || e['entity_type'] == 'institution').toList();
    await storage.write('followed_temples_$userId', templesList);
    await storage.write('organisations', organisations.map((e) => e.toJson()).toList());

    // 5. Connect to realtime updates
    await createChannelIfMissing(entityId);

    // 6. Persist to backend
    try {
      await ApiService.to.followEntity(userId, entityType, entityId);
    } catch (e) {
      debugPrint('[Sangha] Background followEntity API error: $e');
    }
  }

  Future<void> unfollowInstitution(String entityId) async {
    followedOrgIds.remove(entityId);
    followedEntities.removeWhere((e) => (e['entity_id']?.toString() ?? e['id']?.toString()) == entityId);
    followedEntities.refresh();
    organisations.removeWhere((o) => o.id == entityId);
    organisations.refresh();

    final userId = _getUserId();
    final storage = GetStorage();
    final listKey = 'chat_interacted_list_$userId';
    await storage.write('followed_org_ids_$userId', followedOrgIds.toList());
    await storage.write(listKey, followedEntities.toList());
    final templesList = followedEntities.where((e) => e['entity_type'] == 'temple' || e['entity_type'] == 'institution').toList();
    await storage.write('followed_temples_$userId', templesList);
    await storage.write('organisations', organisations.map((e) => e.toJson()).toList());

    try {
      await ApiService.to.unfollowEntity(userId, 'temple', entityId);
    } catch (_) {}
  }

  Future<void> toggleFollowOrg(Map<String, dynamic> org) async {
    final orgId = (org['entity_id'] ?? org['uid'] ?? org['id'] ?? '').toString();
    if (orgId.isEmpty) return;

    if (isOrgFollowed(orgId)) {
      await unfollowInstitution(orgId);
    } else {
      await followInstitution(org);
    }
  }

  String _getUserId() {
    try {
      final auth = Get.find<AuthController>();
      final id = auth.currentUserId;
      if (id.isNotEmpty) return id;
    } catch (_) {}
    try {
      final storage = GetStorage();
      final id = storage.read('user_id');
      if (id != null) return id.toString();
      return '1';
    } catch (_) {
      return '1';
    }
  }

  bool _hasFetchedThisSession = false;

  Future<void> fetchFollowedEntities({bool force = false}) async {
    final userId = _getUserId();
    final storage = GetStorage();

    final listKey = 'chat_interacted_list_$userId';
    final List<dynamic> rawInbox = storage.read<List>(listKey) ?? [];
    final List<dynamic> rawTemples = storage.read<List>('followed_temples_$userId') ?? [];

    final Map<String, Map<String, dynamic>> combined = {};
    for (final e in followedEntities) {
      final id = (e['entity_id'] ?? e['id'] ?? '').toString();
      if (id.isNotEmpty) combined[id] = Map<String, dynamic>.from(e);
    }
    for (final item in rawInbox) {
      if (item is Map) {
        final id = (item['entity_id'] ?? item['id'] ?? '').toString();
        if (id.isNotEmpty && !combined.containsKey(id)) {
          combined[id] = Map<String, dynamic>.from(item);
        }
      }
    }
    for (final item in rawTemples) {
      if (item is Map) {
        final id = (item['entity_id'] ?? item['id'] ?? '').toString();
        if (id.isNotEmpty && !combined.containsKey(id)) {
          combined[id] = Map<String, dynamic>.from(item);
        }
      }
    }
    if (combined.isNotEmpty) {
      followedEntities.assignAll(combined.values.toList());
    }

    // Sync inbox messages list
    inboxMessages.assignAll(followedEntities.map((e) => Message(
      id: e['entity_id']?.toString() ?? '',
      body: e['latest_message']?.toString() ?? '',
      senderId: e['entity_id']?.toString() ?? '',
      senderName: e['name']?.toString() ?? '',
      timestamp: e['time_ago']?.toString() ?? '',
    )).toList());
    storage.write('inbox_messages', inboxMessages.map((e) => e.toJson()).toList());

    final List<dynamic> rawOrgs = storage.read<List>('cached_organizations') ?? [];
    allOrganizations.value = rawOrgs.map((e) => Map<String, dynamic>.from(e)).toList();

    final List<dynamic> rawBuddies = storage.read<List>('cached_dharma_users') ?? [];
    allDharmaUsers.value = rawBuddies.map((e) => Map<String, dynamic>.from(e)).toList();

    _syncDharmaUsersAndSubscribers();

    if (_hasFetchedThisSession && !force) {
      return;
    }

    if (followedEntities.isEmpty && allOrganizations.isEmpty && allDharmaUsers.isEmpty) {
      isLoading.value = true;
    }

    try {
      _hasFetchedThisSession = true;
      try {
        final requests = await ApiService.to.getConnectionRequests(userId);
        pendingRequestTargets.clear();
        acceptedConnections.clear();
        for (final req in requests) {
          final status = req['status']?.toString() ?? '';
          final requesterId = req['requester_user_id']?.toString() ?? '';
          final targetId = req['target_user_id']?.toString() ?? '';
          if (requesterId == userId && status == 'sent') {
            if (targetId.isNotEmpty) pendingRequestTargets.add(targetId);
          }
          if (status == 'accepted') {
            final otherId = requesterId == userId ? targetId : requesterId;
            if (otherId.isNotEmpty) acceptedConnections.add(otherId);
          }
        }
      } catch (_) {}

      try {
        final orgs = await ApiService.to.getAllOrganizations();
        allOrganizations.value = orgs;
        await storage.write('cached_organizations', orgs);
      } catch (e) {
        Get.log('Background fetch orgs error: $e');
      }

      try {
        final remoteFollowed = await ApiService.to.getFollowedEntities(userId);
        bool modified = false;

        // Load cached temples for quick name and avatar lookup
        final cachedTemples = storage.read<List>('temples_cache') ?? [];
        final Map<String, Map<String, dynamic>> templeLookup = {};
        for (final t in cachedTemples) {
          if (t is Map) {
            final uid = (t['uid'] ?? t['id'] ?? '').toString();
            if (uid.isNotEmpty) templeLookup[uid] = Map<String, dynamic>.from(t);
          }
        }
        for (final o in allOrganizations) {
          final uid = (o['entity_id'] ?? o['id'] ?? '').toString();
          if (uid.isNotEmpty && !templeLookup.containsKey(uid)) {
            templeLookup[uid] = o;
          }
        }

        for (var f in remoteFollowed) {
          final targetId = f['target_id']?.toString() ?? f['entity_id']?.toString() ?? '';
          if (targetId.isNotEmpty) {
            if (!followedOrgIds.contains(targetId)) {
              followedOrgIds.add(targetId);
              modified = true;
            }

            final resolved = templeLookup[targetId];
            String name = resolved?['name']?.toString() ?? f['name']?.toString() ?? '';
            if (name.isEmpty || name == 'Institution') {
              final clean = targetId
                  .replaceAll(RegExp(r'^[A-Z]{2}__'), '')
                  .replaceAll(RegExp(r'__\d+$'), '')
                  .replaceAll('_', ' ')
                  .trim();
              name = clean.isNotEmpty ? clean.toTitleCase() : 'Sacred Temple';
            }
            final avatar = resolved?['imageUrl']?.toString() ?? resolved?['avatar']?.toString();
            final entityType = f['entity_type']?.toString() ?? f['target_type']?.toString() ?? 'temple';

            final existingIdx = followedEntities.indexWhere((e) => (e['entity_id']?.toString() ?? e['id']?.toString()) == targetId);
            final remoteTime = (f['updated_at'] ?? f['created_at'] ?? f['timestamp'] ?? '').toString();
            if (existingIdx < 0) {
              followedEntities.add({
                'entity_id': targetId,
                'id': targetId,
                'entity_type': entityType,
                'name': name,
                'avatar': avatar,
                'imageUrl': avatar,
                'latest_message': 'Darshan & Live Updates',
                'time_ago': remoteTime.isNotEmpty ? remoteTime : DateTime.now().toIso8601String(),
                'timestamp': remoteTime.isNotEmpty ? remoteTime : DateTime.now().toIso8601String(),
              });
              modified = true;
            } else {
              final existing = followedEntities[existingIdx];
              if (existing['name'] == 'Institution' || existing['name'] == null) {
                existing['name'] = name;
                modified = true;
              }
              if (avatar != null && existing['avatar'] == null) {
                existing['avatar'] = avatar;
                modified = true;
              }
              final currTime = (existing['timestamp'] ?? existing['time_ago'] ?? '').toString();
              if (currTime == 'Just now' || currTime == 'Followed' || currTime == 'Now' || currTime.isEmpty) {
                if (remoteTime.isNotEmpty) {
                  existing['timestamp'] = remoteTime;
                  existing['time_ago'] = remoteTime;
                  modified = true;
                }
              }
            }
          }
        }

        if (modified) {
          await storage.write('followed_org_ids_$userId', followedOrgIds.toList());
          await storage.write(listKey, followedEntities.toList());
          final templesList = followedEntities.where((e) => e['entity_type'] == 'temple' || e['entity_type'] == 'institution').toList();
          await storage.write('followed_temples_$userId', templesList);
          followedEntities.refresh();
        }
      } catch (e) {
        Get.log('Background fetch followed entities error: $e');
      }

      try {
        final users = await ApiService.to.getAllUsers(userId);
        allDharmaUsers.value = users;
        await storage.write('cached_dharma_users', users);
      } catch (e) {
        Get.log('Background fetch users error: $e');
      }
      
      _syncDharmaUsersAndSubscribers();
    } catch (e) {
      Get.log('Background update error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _syncDharmaUsersAndSubscribers() {
    final storage = GetStorage();
    
    // Map current user level/age details if found in list
    final userId = _getUserId();
    final myDetails = allDharmaUsers.firstWhereOrNull((u) => (u['entity_id'] ?? u['id'])?.toString() == userId);
    if (myDetails != null) {
      currentUser.value = DharmaUser.fromJson(myDetails);
      userLevel.value = currentUser.value?.level ?? 1;
      userAge.value = currentUser.value?.age ?? 0;
    } else {
      userLevel.value = 1;
      userAge.value = 0;
    }

    // Map all users to DharmaUser model
    final List<DharmaUser> users = allDharmaUsers.map((u) => DharmaUser.fromJson(u)).toList();
    dharmaUsers.assignAll(users);
    storage.write('dharma_users', dharmaUsers.map((e) => e.toJson()).toList());

    // Sync last_seen timestamps into cached_last_seen for offline status display
    try {
      final Map<String, dynamic> lastSeenMap = Map<String, dynamic>.from(storage.read<Map>('cached_last_seen') ?? {});
      bool modified = false;
      for (var u in users) {
        if (u.lastSeen != null && u.lastSeen!.isNotEmpty) {
          if (!lastSeenMap.containsKey(u.id)) {
            lastSeenMap[u.id] = u.lastSeen!;
            modified = true;
          }
        }
      }
      if (modified) {
        storage.write('cached_last_seen', lastSeenMap);
      }
    } catch (_) {}

    // Filter organisations: dharma_users filtered by role containing 'temple', 'organisation'
    final orgUsers = users.where((u) =>
      u.roles.any((role) => ['temple', 'organisation'].contains(role.toLowerCase()))
    ).map((u) => Organisation(
      id: u.id,
      name: u.name,
      avatar: u.avatar,
      lastMessage: u.lastMessage,
      timestamp: u.lastMessageTime,
      description: u.location,
    )).toList();

    // Also merge from allOrganizations
    for (var org in allOrganizations) {
      final orgId = (org['entity_id'] ?? org['id'] ?? '').toString();
      if (orgId.isNotEmpty && !orgUsers.any((element) => element.id == orgId)) {
        orgUsers.add(Organisation(
          id: orgId,
          name: org['name']?.toString() ?? '',
          avatar: org['avatar']?.toString(),
          lastMessage: org['latest_message']?.toString(),
          timestamp: org['time_ago']?.toString(),
          description: org['description']?.toString() ?? org['address']?.toString(),
        ));
      }
    }

    // Ensure followed temples/institutions are in the organisations list
    for (var f in followedEntities) {
      final type = (f['entity_type'] ?? f['target_type'] ?? '').toString().toLowerCase();
      if (type == 'temple' || type == 'institution' || type == 'organisation') {
        final fId = (f['entity_id'] ?? f['id'] ?? '').toString();
        if (fId.isNotEmpty && !orgUsers.any((element) => element.id == fId)) {
          orgUsers.add(Organisation(
            id: fId,
            name: f['name']?.toString() ?? 'Unknown',
            avatar: f['avatar']?.toString(),
            lastMessage: f['latest_message']?.toString(),
            timestamp: f['time_ago']?.toString(),
            description: f['description']?.toString(),
          ));
        }
      }
    }

    organisations.assignAll(orgUsers);
    
    // Subscribe to Phoenix channels for each followed organisation
    for (var org in organisations) {
      if (isOrgFollowed(org.id)) {
        subscribeChannel('org_${org.id}');
      }
    }
  }

  // ── Phoenix Channel Sync ───────────────────────────────────────────

  Future<void> subscribeChannel(String channelName) async {
    if (!phoenixChannels.containsKey(channelName)) {
      try {
        RealtimeCommunicationService.to.joinChannel(channelName);
        phoenixChannels[channelName] = true;
      } catch (e) {
        Get.log("Error subscribing to channel $channelName: $e");
      }
    }
  }

  Future<void> createChannelIfMissing(String orgId) async {
    try {
      await ApiService.to.post('/api/channels/create?name=org_$orgId');
    } catch (e) {
      Get.log("Channel creation error or already exists: $e");
    }
    subscribeChannel('org_$orgId');
  }

  void handleChannelMessage(String topic, Map<String, dynamic> payload) {
    final msg = Message.fromJson(payload);
    
    // Add/Update the local inbox messages list
    inboxMessages.insert(0, msg);
    
    // Also, update the organisation's last message
    final orgId = topic.replaceFirst('org_', '');
    final idx = organisations.indexWhere((org) => org.id == orgId);
    if (idx != -1) {
      final updatedOrg = Organisation(
        id: organisations[idx].id,
        name: organisations[idx].name,
        avatar: organisations[idx].avatar,
        lastMessage: msg.body,
        timestamp: msg.timestamp,
        description: organisations[idx].description,
      );
      organisations[idx] = updatedOrg;
    }

    followedEntities.refresh();
  }

  // ── Filtered lists ─────────────────────────────────────────

  Map<String, dynamic> get supportEntry {
    return {
      'entity_id': 'support',
      'entity_type': 'official',
      'name': 'Dharma Kendra Support',
      'latest_message': 'Official support channel',
      'time_ago': DateTime.now().toIso8601String(),
    };
  }

  List<Map<String, dynamic>> get filteredEntities {
    List<Map<String, dynamic>> sourceList;
    if (selectedTab.value == 0) {
      sourceList = followedEntities;
    } else if (selectedTab.value == 1) {
      sourceList = allOrganizations;
    } else {
      sourceList = allDharmaUsers;
    }

    var list = sourceList.where((entity) {
      if (searchQuery.isNotEmpty) {
        final name = (entity['name'] ?? '').toString().toLowerCase();
        if (!name.contains(searchQuery.value.toLowerCase())) {
          return false;
        }
      }

      if (selectedRole.isNotEmpty) {
        final type = (entity['entity_type'] ?? '').toString().toLowerCase();
        final role = (entity['mode'] ?? '').toString().toLowerCase();
        final filter = selectedRole.value.toLowerCase();

        if (filter == 'satsang' && type != 'temple') return false;
        if (filter == 'pilgrim' && type == 'temple') return false;
        if (filter == 'teacher' && type != 'teacher' && role != 'teacher') return false;
      }

      return true;
    }).toList();

    return list;
  }

  // ── Sectioned inbox lists ──────────────────────────────────

  List<Map<String, dynamic>> get pinnedItems {
    return followedEntities.where((e) => isPinned(e)).toList();
  }

  List<Map<String, dynamic>> get archivedItems {
    return followedEntities.where((e) => isArchived(e)).toList();
  }

  List<Map<String, dynamic>> get lockedItems {
    return followedEntities.where((e) => isLocked(e)).toList();
  }

  List<Map<String, dynamic>> get activeItems {
    return followedEntities.where((e) =>
        !isPinned(e) && !isArchived(e) && !isLocked(e) && !isBlocked(e)
    ).toList();
  }

  bool isOrgEntity(Map<String, dynamic> e) {
    final type = (e['entity_type'] ?? e['target_type'] ?? '').toString().toLowerCase();
    return type == 'temple' || type == 'institution' || type == 'organisation';
  }

  bool isConsultantEntity(Map<String, dynamic> e) {
    final type = (e['entity_type'] ?? '').toString();
    final mode = (e['mode'] ?? '').toString();
    final role = (e['role'] ?? '').toString();
    final specialty = (e['specialty'] ?? '').toString();
    return type.toLowerCase() == 'consultant' ||
        DharmaRoles.isConsultant(type) ||
        DharmaRoles.isConsultant(mode) ||
        DharmaRoles.isConsultant(role) ||
        (specialty.isNotEmpty && DharmaRoles.isConsultant(specialty));
  }

  List<Map<String, dynamic>> get orgInboxItems {
    return followedEntities.where((e) => isOrgEntity(e)).toList();
  }

  int get unreadCount {
    return followedEntities.where((e) {
      final badge = e['unread_count'];
      return badge is int && badge > 0;
    }).length;
  }

  Future<bool> checkChatAllowed(String targetUserId) async {
    final myId = _getUserId();
    try {
      return await ApiService.to.isFollowing(myId, 'user', targetUserId);
    } catch (_) {
      return false;
    }
  }

  void recordConsultInteraction({
    required String providerId,
    required String name,
    required String specialty,
    required String roomId,
    String? latestMessage,
  }) {
    final userId = _getUserId();
    final storage = GetStorage();
    final key = 'consult_interacted_list_$userId';
    final List<dynamic> raw = storage.read<List>(key) ?? [];
    final List<Map<String, dynamic>> list = raw.map((e) => Map<String, dynamic>.from(e)).toList();
    
    final existingIdx = list.indexWhere((item) => item['entity_id'] == providerId);
    final data = {
      'entity_id': providerId,
      'entity_type': 'consultant',
      'name': name,
      'specialty': specialty,
      'room_id': roomId,
      'latest_message': latestMessage ?? 'Tap to chat',
      'time_ago': 'Just now',
      'timestamp': DateTime.now().toIso8601String(),
    };
    
    if (existingIdx != -1) {
      list.removeAt(existingIdx);
    }
    list.insert(0, data);
    storage.write(key, list);
    consultedUsers.assignAll(list);
  }

  void recordInstTopicInteraction({
    required String institutionId,
    required String institutionName,
    required String topicSlug,
    required String topicTitle,
    String? latestMessage,
  }) {
    final userId = _getUserId();
    final storage = GetStorage();
    final key = 'inst_topic_interacted_$userId';
    final List<dynamic> raw = storage.read<List>(key) ?? [];
    final List<Map<String, dynamic>> list = raw.map((e) => Map<String, dynamic>.from(e)).toList();
    
    final roomId = '${institutionId}_$topicSlug';
    final existingIdx = list.indexWhere((item) => item['room_id'] == roomId);
    
    final data = {
      'entity_id': institutionId,
      'entity_type': 'inst_topic',
      'name': '$institutionName — $topicTitle',
      'room_id': roomId,
      'topic_slug': topicSlug,
      'topic_title': topicTitle,
      'institution_name': institutionName,
      'latest_message': latestMessage ?? 'Tap to chat',
      'time_ago': 'Just now',
      'timestamp': DateTime.now().toIso8601String(),
    };
    
    if (existingIdx != -1) {
      list.removeAt(existingIdx);
    }
    list.insert(0, data);
    storage.write(key, list);
    instTopicInteracted.assignAll(list);
  }
}
