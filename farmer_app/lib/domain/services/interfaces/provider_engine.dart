abstract class ProviderEngine {
  Future<String> registerProvider(String userId, String providerType, String bio);
  Future<void> verifyProvider(String providerId, String verifierId);
}
