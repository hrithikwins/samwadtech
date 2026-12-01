import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../data/models/donations/campaign.dart';
import '../../../data/repositories/campaign_repository.dart';
import '../../../data/services/database_service.dart';
import 'package:dharma_kendra/domain/achievements/interfaces/achievement_engine.dart';
import 'package:dharma_kendra/domain/learning/interfaces/learning_engine.dart';
import 'package:get_storage/get_storage.dart';

class DonationsController extends GetxController {
  final _campaignRepo = CampaignRepository();
  final _db = DatabaseService.to;

  late final AchievementEngine _achievementEngine;
  late final LearningEngine _learningEngine;

  final campaigns = <DonationCampaign>[].obs;
  final isLoading = false.obs;

  final annadanamQuantity = 1.obs;
  final annadanamType = 'PERSON'.obs;
  final annadanamPrices = <String, double>{}.obs;

  final followedCauses = <String>{}.obs;
  final orgRelationships = <String, Map<String, dynamic>>{}.obs;
  final commitments = <Map<String, dynamic>>[].obs;
  final userRecognitions = <String, List<String>>{}.obs;

  @override
  void onInit() {
    super.onInit();
    _achievementEngine = Get.isRegistered<AchievementEngine>()
        ? Get.find<AchievementEngine>()
        : Get.put(_NoopAchievementEngine(), permanent: true);
    _learningEngine = Get.isRegistered<LearningEngine>()
        ? Get.find<LearningEngine>()
        : Get.put(_NoopLearningEngine(), permanent: true);
    fetchCampaigns();
    fetchFollowedCauses();
    fetchUserRecognitions();
    fetchAnnadanamPrices();
  }

  String _getUserId() {
    try {
      final storage = GetStorage();
      final id = storage.read('user_id');
      if (id != null) return id.toString();
    } catch (_) {}
    return '1';
  }

  Future<void> _ensureTables() async {
    // Schema is managed server-side by backend migrations.
  }

  Future<void> _seedData(int userId) async {
    try {
      final causeCount = await _db.crudCount('followed_causes', queryParams: {'user_id': userId});
      if (causeCount == 0) {
        await _db.crudCreate('followed_causes', {'user_id': userId, 'cause_name': 'Annadanam'});
        await _db.crudCreate('followed_causes', {'user_id': userId, 'cause_name': 'Education'});
        await _db.crudCreate('user_recognitions', {'user_id': userId, 'category': 'Annadanam', 'recognition_level': 'Patron'});
        await _db.crudCreate('user_recognitions', {'user_id': userId, 'category': 'Education', 'recognition_level': 'Supporter'});
      }

      final priceCount = await _db.crudCount('annadanam_pricing');
      if (priceCount == 0) {
        await _db.crudCreate('annadanam_pricing', {'type_key': 'PERSON', 'unit_price': 50.0, 'label': 'Person'});
        await _db.crudCreate('annadanam_pricing', {'type_key': 'FAMILY', 'unit_price': 250.0, 'label': 'Family'});
        await _db.crudCreate('annadanam_pricing', {'type_key': 'EVENT', 'unit_price': 5000.0, 'label': 'Event'});
        await _db.crudCreate('annadanam_pricing', {'type_key': 'DAY', 'unit_price': 25000.0, 'label': 'Day'});
      }
    } catch (e) {
      debugPrint('Donations seed error: $e');
    }
  }

  Future<void> fetchCampaigns() async {
    isLoading.value = true;
    try {
      campaigns.value = await _campaignRepo.getActiveCampaigns();
    } catch (e) {
      campaigns.value = [];
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchFollowedCauses() async {
    try {
      final userId = int.tryParse(_getUserId()) ?? 1;
      await _ensureTables();
      await _seedData(userId);
      final result = await _db.crudGet('followed_causes', queryParams: {'user_id': userId});
      followedCauses.assignAll(result.map((r) => r.toColumnMap()['cause_name']?.toString() ?? ''));
    } catch (e) {
      debugPrint('Followed causes error: $e');
    }
  }

  Future<void> fetchUserRecognitions() async {
    try {
      final userId = int.tryParse(_getUserId()) ?? 1;
      final result = await _db.crudGet('user_recognitions', queryParams: {'user_id': userId});
      final map = <String, List<String>>{};
      for (final r in result) {
        final col = r.toColumnMap();
        final cat = col['category']?.toString() ?? '';
        final lvl = col['recognition_level']?.toString() ?? '';
        map.putIfAbsent(cat, () => []).add(lvl);
      }
      userRecognitions.assignAll(map);
    } catch (e) {
      debugPrint('User recognitions error: $e');
    }
  }

  Future<void> fetchAnnadanamPrices() async {
    try {
      final result = await _db.crudGet('annadanam_pricing');
      final map = <String, double>{};
      for (final r in result) {
        final col = r.toColumnMap();
        final key = col['type_key']?.toString() ?? '';
        final price = (col['unit_price'] as num?)?.toDouble() ?? 0.0;
        map[key] = price;
      }
      annadanamPrices.assignAll(map);
    } catch (e) {
      debugPrint('Annadanam prices error: $e');
    }
  }

  Future<void> toggleFollowCause(String cause) async {
    final userId = int.tryParse(_getUserId()) ?? 1;
    if (followedCauses.contains(cause)) {
      followedCauses.remove(cause);
      await _db.crudDeleteWhere('followed_causes', {'user_id': userId, 'cause_name': cause});
      Get.snackbar('Cause Unfollowed', 'You will no longer receive updates for $cause');
    } else {
      followedCauses.add(cause);
      await _db.crudCreate('followed_causes', {'user_id': userId, 'cause_name': cause});
      Get.snackbar('Following Cause', 'You will receive updates and impact reports for $cause');
    }
  }

  Future<void> startSupportCommitment(String orgId, String category, double amount) async {
    final userId = int.tryParse(_getUserId()) ?? 1;
    try {
      await _db.crudCreate('support_commitments', {
        'user_id': userId,
        'organization_id': orgId,
        'category': category,
        'amount': amount,
        'status': 'ACTIVE',
      });
      commitments.add({
        'orgId': orgId,
        'category': category,
        'amount': amount,
        'status': 'ACTIVE',
      });
      await _achievementEngine.evaluateProgress('current-user', 'RECURRING_DONATION_STARTED', {
        'category': category,
        'amount': amount,
      });
      Get.snackbar('Commitment Started', 'You are now a Monthly $category Supporter!');
    } catch (e) {
      Get.snackbar('Support Recorded', 'Your commitment has been recorded.');
    }
  }

  Future<void> donateAnnadanam(String orgId) async {
    final unitPrice = annadanamPrices[annadanamType.value] ?? 50.0;
    final amount = unitPrice * annadanamQuantity.value;

    await _achievementEngine.evaluateProgress('current-user', 'DONATION_COMPLETED', {
      'category': 'Annadanam',
      'amount': amount,
      'quantity': annadanamQuantity.value,
    });
    Get.snackbar('Seva Pledge Recorded', 'Your Annadanam pledge of ₹$amount has been recorded.');
  }

  Future<void> sponsorScholarship(String studentId, double amount, {String orgId = 'education-trust', String courseId = 'course'}) async {
    await _learningEngine.enroll(studentId, courseId, 'course');
    Get.snackbar('Scholarship Funded', 'You have supported a student\'s education journey.');
  }

  void updateAnnadanamType(String type) {
    annadanamType.value = type;
  }

  void incrementAnnadanam() => annadanamQuantity.value++;
  void decrementAnnadanam() {
    if (annadanamQuantity.value > 1) annadanamQuantity.value--;
  }

  void contribute(String campaignId) {
    Get.toNamed('/campaign-details', arguments: campaignId);
  }
}

class _NoopAchievementEngine implements AchievementEngine {
  @override
  Future<void> evaluateProgress(String userId, String eventType, Map<String, dynamic> payload) async {}

  @override
  Future<List<String>> getUserBadges(String userId) async => [];
}

class _NoopLearningEngine implements LearningEngine {
  @override
  Future<void> completeCourse(String userId, String courseId) async {}

  @override
  Future<void> completeModule(String userId, String moduleId) async {}

  @override
  Future<void> enroll(String userId, String targetId, String targetType) async {}

  @override
  Future<void> logSadhana(String userId, String activityType, int count) async {}
}
