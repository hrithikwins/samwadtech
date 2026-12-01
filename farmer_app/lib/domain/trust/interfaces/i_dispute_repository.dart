import 'package:dharma_kendra/domain/trust/entities/dispute.dart';

abstract class IDisputeRepository {
  Future<Dispute?> getById(String id);
  Future<List<Dispute>> getByParticipant(String entityId);
  Future<void> createDispute(Dispute dispute);
  Future<void> resolveDispute(DisputeResolution resolution);
}
