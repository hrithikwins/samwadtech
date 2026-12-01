import '../services/database_service.dart';

class KYCRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<String> getVerificationStatus(String userId) async {
    try {
      final result = await _db.crudGet('dharma_users', queryParams: {'id': userId});
      if (result.isEmpty) return 'PENDING';
      return (result.first.toColumnMap()['role'] ?? result.first[0]).toString();
    } catch (e) {
      return 'PENDING';
    }
  }

  Future<void> updatePersona(String userId, String role) async {
    await _db.crudUpdate('dharma_users', userId, {'role': role});
  }
}
