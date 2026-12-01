import 'package:dharma_kendra/domain/trust/entities/governance.dart';

abstract class IGovernanceRepository {
  Future<GovernancePolicy?> getPolicy(String id);
  Future<List<GovernancePolicy>> getPoliciesByOwner(String ownerId);
  Future<void> savePolicy(GovernancePolicy policy);
  Future<void> executeAction(GovernanceAction action);
  Future<List<GovernanceAuthority>> getAuthorities(String scope);
}
