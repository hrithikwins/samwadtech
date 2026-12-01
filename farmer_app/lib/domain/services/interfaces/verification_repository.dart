import 'package:dharma_kendra/domain/services/entities/provider_verification.dart';

abstract class VerificationRepository {
  Future<ProviderVerification?> getByEntityId(String entityId);
  Future<void> save(ProviderVerification verification);
}
