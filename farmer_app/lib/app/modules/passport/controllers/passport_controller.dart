import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/services/database_service.dart';
import '../../auth/controllers/auth_controller.dart';

class PassportSection {
  final IconData icon;
  final String title;
  final Color accentColor;
  final List<PassportEntry> entries;

  const PassportSection({
    required this.icon,
    required this.title,
    required this.accentColor,
    required this.entries,
  });
}

class PassportEntry {
  final String label;
  final String? subtitle;
  final IconData statusIcon;
  final Color? statusColor;

  const PassportEntry({
    required this.label,
    this.subtitle,
    required this.statusIcon,
    this.statusColor,
  });
}

IconData _iconFromString(String name) {
  switch (name) {
    case 'volunteer_activism_outlined': return Icons.volunteer_activism_outlined;
    case 'flight_takeoff': return Icons.flight_takeoff;
    case 'event': return Icons.event;
    case 'favorite_outline': return Icons.favorite_outline;
    case 'menu_book': return Icons.menu_book;
    case 'check_circle': return Icons.check_circle;
    case 'star': return Icons.star;
    case 'emoji_events': return Icons.emoji_events;
    case 'favorite': return Icons.favorite;
    case 'play_circle_outline': return Icons.play_circle_outline;
    default: return Icons.circle;
  }
}

Color _colorFromHex(String hex) {
  hex = hex.replaceAll('#', '');
  if (hex.length != 6 && hex.length != 8) return AppColors.governmentBlue;
  final colorInt = int.parse(hex, radix: 16);
  if (hex.length == 6) return Color(0xFF000000 | colorInt);
  return Color(colorInt);
}

class PassportController extends GetxController {
  final DatabaseService _db = DatabaseService.to;
  final isLoading = false.obs;

  final sankalpas = <Map<String, dynamic>>[].obs;
  final sadhanaLogs = <Map<String, dynamic>>[].obs;
  final achievements = <Map<String, dynamic>>[].obs;
  final sections = <PassportSection>[].obs;

  // Real-time user statistics from database
  final connectionCount = 0.obs;
  final followersCount = 0.obs;
  final followingCount = 0.obs;
  final institutionsCount = 0.obs;
  final requestsCount = 0.obs;
  final messagesCount = 0.obs;
  final callsCount = 0.obs;

  int get profileCompleteness {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return 0;
    
    double score = 0;
    // Core Identity (35%)
    if (user.name.isNotEmpty) score += 5;
    if (user.username != null && user.username!.isNotEmpty) score += 5;
    if (user.email.isNotEmpty) score += 5;
    if (user.phone != null && user.phone!.isNotEmpty) score += 5;
    if (user.gender != null && user.gender!.isNotEmpty) score += 5;
    if (user.dateOfBirth != null) score += 5;
    if (user.biography != null && user.biography!.isNotEmpty) score += 5;

    // Location (15%)
    if (user.country != null && user.country!.isNotEmpty) score += 3;
    if (user.state != null && user.state!.isNotEmpty) score += 3;
    if (user.city != null && user.city!.isNotEmpty) score += 3;
    if (user.pincode != null && user.pincode!.isNotEmpty) score += 3;
    if (user.address != null && user.address!.isNotEmpty) score += 3;

    // Dharma Profile (30%)
    if (user.gotra != null && user.gotra!.isNotEmpty) score += 5;
    if (user.sampradaya != null && user.sampradaya!.isNotEmpty) score += 5;
    if (user.guruName != null && user.guruName!.isNotEmpty) score += 5;
    if (user.spiritualInterests.isNotEmpty) score += 5;
    if (user.dailySadhana != null && user.dailySadhana!.isNotEmpty) score += 5;
    if (user.favoriteScriptures.isNotEmpty) score += 5;

    // Socials (20%)
    if (user.website != null && user.website!.isNotEmpty) score += 4;
    if (user.instagram != null && user.instagram!.isNotEmpty) score += 4;
    if (user.xTwitter != null && user.xTwitter!.isNotEmpty) score += 4;
    if (user.linkedin != null && user.linkedin!.isNotEmpty) score += 4;
    if (user.youtube != null && user.youtube!.isNotEmpty) score += 4;

    return score.round();
  }

  List<Map<String, String>> get missingRequiredFields {
    final user = Get.find<AuthController>().currentUser.value;
    final list = <Map<String, String>>[];
    if (user == null) return list;

    if (user.email.isEmpty) list.add({'field': 'Email', 'label': 'Add Email Address', 'label_hi': 'ईमेल जोड़ें'});
    if (user.phone == null || user.phone!.isEmpty) list.add({'field': 'Phone', 'label': 'Add Phone Number', 'label_hi': 'फ़ोन नंबर जोड़ें'});
    if (user.gotra == null || user.gotra!.isEmpty) list.add({'field': 'Gotra', 'label': 'Add Gotra Lineage', 'label_hi': 'गोत्र वंश जोड़ें'});
    if (user.sampradaya == null || user.sampradaya!.isEmpty) list.add({'field': 'Sampradaya', 'label': 'Select Sampradaya', 'label_hi': 'सम्प्रदाय चुनें'});
    if (user.city == null || user.city!.isEmpty) list.add({'field': 'City', 'label': 'Set Sacred Geography / City', 'label_hi': 'पवित्र नगर / स्थान चुनें'});
    
    return list;
  }

  String get userName => _userDisplayName();
  String _userDisplayName() {
    try {
      final user = Get.find<AuthController>().currentUser.value;
      if (user != null && user.name.isNotEmpty) return user.name;
      final storage = GetStorage();
      return storage.read('user_name')?.toString() ?? 'Seeker';
    } catch (_) {
      return 'Seeker';
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchPassportData();
  }

  Future<void> _fetchSections(int userId) async {
    try {
      final sectionRes = await _db.crudGet(
        'passport_sections',
        queryParams: {'user_id': userId.toString()},
      );
      final sectionRows = sectionRes.map((r) => r.toColumnMap()).toList();
      sectionRows.sort((a, b) => ((a['sort_order'] as int?) ?? 0).compareTo((b['sort_order'] as int?) ?? 0));

      final built = <PassportSection>[];
      for (final sRow in sectionRows) {
        final sectionId = sRow['id'];
        final entryRes = await _db.crudGet(
          'passport_entries',
          queryParams: {'section_id': sectionId.toString(), 'user_id': userId.toString()},
        );
        final entryRows = entryRes.map((r) => r.toColumnMap()).toList();

        final entries = entryRows.map((e) => PassportEntry(
          label: e['label']?.toString() ?? '',
          subtitle: e['subtitle']?.toString(),
          statusIcon: _iconFromString(e['status_icon']?.toString() ?? ''),
          statusColor: e['status_color'] != null ? _colorFromHex(e['status_color']!.toString()) : null,
        )).toList();

        built.add(PassportSection(
          icon: _iconFromString(sRow['icon_name']?.toString() ?? ''),
          title: sRow['title']?.toString() ?? '',
          accentColor: _colorFromHex(sRow['accent_color']?.toString() ?? ''),
          entries: entries,
        ));
      }
      sections.value = built;
    } catch (e) {
      debugPrint('Passport sections fetch error: $e');
    }
  }

  String _getUserId() {
    try {
      final user = Get.find<AuthController>().currentUser.value;
      if (user != null && user.id.isNotEmpty && user.id != '00000000-0000-0000-0000-000000000000') {
        return user.id;
      }
      final storage = GetStorage();
      final id = storage.read('user_id');
      if (id != null) return id.toString();
      return '1';
    } catch (_) {
      return '1';
    }
  }

  Future<void> fetchPassportData() async {
    isLoading.value = true;
    try {
      final userId = _getUserId();
      final userIdInt = int.tryParse(userId) ?? 0;

      await _fetchSections(userIdInt);
      await _fetchStats(userIdInt);

      final sankalpaRes = await _db.crudGet(
        'sankalpas',
        queryParams: {'user_id': userIdInt.toString()},
      );
      sankalpas.value = sankalpaRes.map((r) => r.toColumnMap()).toList();

      final logRes = await _db.crudGet(
        'sadhana_logs',
        queryParams: {'user_id': userIdInt.toString()},
        limit: 10,
      );
      sadhanaLogs.value = logRes.map((r) => r.toColumnMap()).toList();

      final achievementRes = await _db.crudGet(
        'sadhana_achievements',
        queryParams: {'user_id': userIdInt.toString()},
      );
      achievements.value = achievementRes.map((r) => r.toColumnMap()).toList();
    } catch (e) {
      debugPrint('Passport fetch error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchStats(int userIdInt) async {
    try {
      connectionCount.value = await _db.crudCount(
        'dharma_connections',
        queryParams: {'user_id': userIdInt.toString(), 'entity_type': 'user'},
      );

      followersCount.value = await _db.crudCount(
        'follows',
        queryParams: {'entity_type': 'user', 'entity_id': userIdInt.toString()},
      );

      followingCount.value = await _db.crudCount(
        'follows',
        queryParams: {'user_id': userIdInt.toString(), 'entity_type': 'user'},
      );

      institutionsCount.value = await _db.crudCount(
        'follows',
        queryParams: {'user_id': userIdInt.toString(), 'entity_type': 'institution'},
      );

      requestsCount.value = await _db.crudCount(
        'dharma_connection_requests',
        queryParams: {'target_user_id': userIdInt.toString()},
      );

      messagesCount.value = await _db.crudCount(
        'dharma_offline_messages',
        queryParams: {'recipient_id': userIdInt.toString()},
      );

      final callerCount = await _db.crudCount(
        'dharma_call_logs',
        queryParams: {'caller_id': userIdInt.toString()},
      );
      final calleeCount = await _db.crudCount(
        'dharma_call_logs',
        queryParams: {'callee_id': userIdInt.toString()},
      );
      callsCount.value = callerCount + calleeCount;
    } catch (e) {
      debugPrint('Error fetching stats: $e');
    }
  }

  Future<void> logSadhana(String type, int value, {int? sankalpaId}) async {
    final userId = _getUserId();
    final userIdInt = int.tryParse(userId) ?? 0;
    isLoading.value = true;

    try {
      await _db.crudCreate('sadhana_logs', {
        'user_id': userIdInt,
        'sankalpa_id': sankalpaId,
        'log_type': type,
        'value': value,
      });

      if (sankalpaId != null) {
        final existingSankalpa = await _db.crudGet('sankalpas', queryParams: {'id': sankalpaId.toString()});
        if (existingSankalpa.isNotEmpty) {
          final current = existingSankalpa.first.toColumnMap()['current_value'] as int? ?? 0;
          await _db.crudUpdate('sankalpas', sankalpaId.toString(), {
            'current_value': current + value,
          });
        }
      }

      final existingUser = await _db.crudGet('dharma_users', queryParams: {'id': userIdInt.toString()});
      if (existingUser.isNotEmpty) {
        final currentXp = existingUser.first.toColumnMap()['reputation_xp'] as int? ?? 0;
        await _db.crudUpdate('dharma_users', userIdInt.toString(), {
          'reputation_xp': currentXp + value * 10,
        });
      }

      final auth = Get.find<AuthController>();
      final updatedUser = await auth.getUserById(userId);
      if (updatedUser != null) {
        auth.saveSession(updatedUser);
        auth.currentUser.value = updatedUser;
      }
    } catch (e) {
      debugPrint('Sadhana logging error: $e');
    } finally {
      isLoading.value = false;
      await fetchPassportData();
    }
  }
}
