import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import 'package:get_storage/get_storage.dart';
import '../../models/consultation/consultation_models.dart';
import '../database_service.dart';
import '../../../modules/auth/controllers/auth_controller.dart';

class ConsultationAggregateService extends GetxService {
  static ConsultationAggregateService get to => Get.find();

  final DatabaseService _db = Get.find<DatabaseService>();
  final _uuid = const Uuid();

  Future<ConsultationAggregateService> init() async {
    return this;
  }

  Future<ConsultationRoom> createRoom({
    required String providerId,
    required String userId,
    required String consultantType,
    required String title,
    bool isAnonymous = false,
    String? userAlias,
  }) async {
    final ids = [userId, providerId]..sort();
    final roomId = ids.join('_');
    final now = DateTime.now();

    final room = ConsultationRoom(
      id: roomId,
      title: title,
      providerId: providerId,
      userId: userId,
      isAnonymous: isAnonymous,
      userAlias: userAlias,
      consultantType: consultantType,
      status: 'active',
      createdAt: now,
      lastActivityAt: now,
      metadata: {},
    );

    final storage = GetStorage();
    final key = 'consult_rooms_$userId';
    final List<dynamic> rawRooms = storage.read<List>(key) ?? [];
    final List<Map<String, dynamic>> rooms = rawRooms.map((e) => Map<String, dynamic>.from(e)).toList();
    rooms.removeWhere((r) => r['id'] == roomId);
    rooms.insert(0, room.toJson());
    await storage.write(key, rooms);

    return room;
  }

  Future<List<ConsultationRoom>> getRoomsForUser(String userId) async {
    final storage = GetStorage();
    final key = 'consult_rooms_$userId';
    final List<dynamic> rawRooms = storage.read<List>(key) ?? [];
    return rawRooms.map((e) => ConsultationRoom.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<ConsultationRoom?> getRoomById(String roomId) async {
    String currentUserId = 'current-user-id';
    try {
      currentUserId = Get.find<AuthController>().currentUserId;
    } catch (_) {}
    final rooms = await getRoomsForUser(currentUserId);
    return rooms.firstWhereOrNull((r) => r.id == roomId);
  }

  Future<List<ConsultationTimelineEvent>> getTimelineEvents(
      String roomId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return [
      ConsultationTimelineEvent(
        id: _uuid.v4(),
        roomId: roomId,
        eventType: 'room_created',
        title: 'Consultation Created',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
    ];
  }

  Future<List<ConsultationRecommendation>> getRecommendations(
      String roomId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return [];
  }

  Future<List<ConsultationDocument>> getDocuments(String roomId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return [];
  }
}
