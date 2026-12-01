import '../services/database_service.dart';

abstract class IOrganizationRepository {
  Future<Map<String, dynamic>?> getOrgDetails(String orgId);
  Future<List<Map<String, dynamic>>> getOrgMembers(String orgId);
  Future<List<Map<String, dynamic>>> getOrgVolunteers(String orgId);
  Future<List<Map<String, dynamic>>> getOrgTeachers(String orgId);
  Future<List<Map<String, dynamic>>> getOrgAchievements(String orgId);
}

class OrganizationRepository implements IOrganizationRepository {
  final DatabaseService _db = DatabaseService.to;

  @override
  Future<Map<String, dynamic>?> getOrgDetails(String orgId) async {
    try {
      final result = await _db.crudGet(
        'institutional_governance',
        queryParams: {'id': orgId},
      );

      if (result.isEmpty) return null;

      final col = result.first.toColumnMap();
      return {
        'id': col['id']?.toString() ?? orgId,
        'name': col['name']?.toString() ?? '',
        'trust': col['trust_name']?.toString() ?? '',
        'contact': col['contact_details']?.toString() ?? '',
        'regNo': col['registration_number']?.toString() ?? '',
        'history': col['history_summary']?.toString() ?? '',
      };
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getOrgMembers(String orgId) async {
    try {
      final members = await _db.crudGet('institution_members', queryParams: {'org_id': orgId});
      if (members.isEmpty) return [];

      final users = await _db.crudGet('dharma_users');
      final userMap = <String, Map<String, dynamic>>{};
      for (final u in users) {
        final col = u.toColumnMap();
        final id = col['id']?.toString();
        if (id != null) userMap[id] = col;
      }

      return members.map((row) {
        final col = row.toColumnMap();
        final userId = col['user_id']?.toString() ?? '';
        final user = userMap[userId];
        final name = user?['name']?.toString() ?? user?['username']?.toString() ?? user?['email']?.toString() ?? 'member';
        final joined = col['joined_at']?.toString() ?? '';
        return {
          'name': name.contains('@') ? name.split('@')[0] : name,
          'role': col['role_in_org']?.toString() ?? 'MEMBER',
          'joined': joined.contains(' ') ? joined.split(' ')[0] : joined,
        };
      }).toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getOrgVolunteers(String orgId) async {
    try {
      final members = await _db.crudGet('institution_members', queryParams: {'org_id': orgId});
      final allowedRoles = {'VOLUNTEER', 'SEVAK', 'FOLLOWER'};
      final volunteerMembers = members.where((m) {
        final role = m.toColumnMap()['role_in_org']?.toString().toUpperCase();
        return allowedRoles.contains(role);
      }).take(20).toList();

      if (volunteerMembers.isNotEmpty) {
        final users = await _db.crudGet('dharma_users');
        final userMap = <String, Map<String, dynamic>>{};
        for (final u in users) {
          final col = u.toColumnMap();
          final id = col['id']?.toString();
          if (id != null) userMap[id] = col;
        }

        return volunteerMembers.map((row) {
          final col = row.toColumnMap();
          final userId = col['user_id']?.toString() ?? '';
          final user = userMap[userId];
          final email = user?['email']?.toString() ?? 'volunteer';
          return {
            'name': email.contains('@') ? email.split('@')[0] : email,
            'role': col['role_in_org']?.toString() ?? 'VOLUNTEER',
            'status': 'ACTIVE',
          };
        }).toList();
      }
    } catch (_) {}

    return [];
  }

  @override
  Future<List<Map<String, dynamic>>> getOrgTeachers(String orgId) async {
    try {
      final members = await _db.crudGet('institution_members', queryParams: {'org_id': orgId});
      final teacherRoles = {'TEACHER', 'PANDIT', 'ACHARYA', 'GURU'};
      final teacherMembers = members.where((m) {
        final role = m.toColumnMap()['role_in_org']?.toString().toUpperCase();
        return teacherRoles.contains(role);
      }).take(20).toList();

      if (teacherMembers.isNotEmpty) {
        final users = await _db.crudGet('dharma_users');
        final userMap = <String, Map<String, dynamic>>{};
        for (final u in users) {
          final col = u.toColumnMap();
          final id = col['id']?.toString();
          if (id != null) userMap[id] = col;
        }

        return teacherMembers.map((row) {
          final col = row.toColumnMap();
          final userId = col['user_id']?.toString() ?? '';
          final user = userMap[userId];
          final email = user?['email']?.toString() ?? 'teacher';
          return {
            'name': email.contains('@') ? email.split('@')[0] : email,
            'role': col['role_in_org']?.toString() ?? 'TEACHER',
            'specialty': 'Vedanta',
          };
        }).toList();
      }
    } catch (_) {}

    return [];
  }

  @override
  Future<List<Map<String, dynamic>>> getOrgAchievements(String orgId) async {
    try {
      final result = await _db.crudGet(
        'organization_achievements',
        queryParams: {'org_id': orgId},
      );

      return result
          .map(
            (row) {
              final col = row.toColumnMap();
              return {
                'name': col['badge_name']?.toString() ?? '',
                'description': col['badge_description']?.toString() ?? '',
                'awardedAt': col['criteria_met_at']?.toString() ?? '',
              };
            },
          )
          .toList();
    } catch (e) {
      return [];
    }
  }
}
