import 'package:dharma_kendra/domain/services/entities/credential.dart';

abstract class CredentialRepository {
  Future<Credential?> getById(String id);
  Future<List<Credential>> getByProfileId(String profileId);
  Future<void> save(Credential credential);
}
