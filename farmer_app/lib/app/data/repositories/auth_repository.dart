import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../services/database_service.dart';
import '../models/user_model.dart';

class AuthRepository {
  final DatabaseService _db = DatabaseService.to;

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  Future<UserModel?> login(String loginId, String password) async {
    final hashed = _hashPassword(password);
    var result = await _db.crudGet('dharma_users', queryParams: {'email': loginId});
    if (result.isEmpty) {
      result = await _db.crudGet('dharma_users', queryParams: {'username': loginId});
    }
    if (result.isEmpty) return null;
    final userMap = result.first.toColumnMap();
    if (userMap['password_hash'] != hashed) return null;
    return UserModel.fromMap(userMap);
  }

  Future<UserModel?> signup({
    required String name,
    required String email,
    String? username,
    required String password,
    String? phone,
  }) async {
    final effectiveUsername = (username != null && username.isNotEmpty)
        ? username
        : email.split('@').first;
    final hashed = _hashPassword(password);
    final result = await _db.crudCreate('dharma_users', {
      'email': email,
      'username': effectiveUsername,
      'password_hash': hashed,
      'name': name,
      'phone': phone ?? '',
      'role': 'SEEKER',
    });
    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first.toColumnMap());
  }

  Future<UserModel?> getUserById(String id) async {
    final result = await _db.crudGet(
      'dharma_users',
      queryParams: {'id': id},
    );
    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first.toColumnMap());
  }

  Future<void> updateRole(String userId, String role) async {
    await _db.crudUpdate('dharma_users', userId, {'role': role});
  }

  Future<void> updateSpiritualProfile({
    required String userId,
    required String role,
    required String gotra,
    required String sampradaya,
    required String parampara,
  }) async {
    await _db.crudUpdate('dharma_users', userId, {
      'role': role,
      'gotra': gotra,
      'sampradaya': sampradaya,
      'parampara': parampara,
    });
  }

  Future<bool> emailExists(String email) async {
    final count = await _db.crudCount('dharma_users', queryParams: {'email': email.toLowerCase()});
    return count > 0;
  }

  Future<bool> usernameExists(String username) async {
    final count = await _db.crudCount('dharma_users', queryParams: {'username': username.toLowerCase()});
    return count > 0;
  }

  Future<UserModel?> findByEmail(String email) async {
    final result = await _db.crudGet('dharma_users', queryParams: {'email': email.toLowerCase()});
    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first.toColumnMap());
  }

  Future<UserModel?> signupWithGoogle({
    required String name,
    required String email,
    required String username,
    String? googleId,
    String? introducedByUsername,
    String role = 'SEEKER',
  }) async {
    final dummyPassword = 'google_oauth_${googleId ?? DateTime.now().millisecondsSinceEpoch}';
    final hashed = _hashPassword(dummyPassword);

    int? introducedById;
    if (introducedByUsername != null && introducedByUsername.trim().isNotEmpty) {
      final cleanInviter = introducedByUsername.trim().replaceAll('@', '').toLowerCase();
      try {
        final inviterResult = await _db.crudGet(
          'dharma_users',
          queryParams: {'username': cleanInviter},
        );
        if (inviterResult.isNotEmpty) {
          final idVal = inviterResult.first.toColumnMap()['id'];
          if (idVal is int) {
            introducedById = idVal;
          } else if (idVal != null) {
            introducedById = int.tryParse(idVal.toString());
          }
        }
      } catch (e) {
        // Fallback gracefully if lookup fails
      }
    }

    final result = await _db.crudCreate(
      'dharma_users',
      {
        'email': email,
        'username': username,
        'password_hash': hashed,
        'name': name,
        'phone': '',
        'role': role,
        if (introducedById != null) 'introduced_by_user_id': introducedById,
        'onboarding_completed': true,
      },
    );
    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first.toColumnMap());
  }
}
