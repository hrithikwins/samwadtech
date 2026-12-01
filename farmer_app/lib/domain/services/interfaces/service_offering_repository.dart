import 'package:dharma_kendra/domain/services/entities/service_offering.dart';

abstract class ServiceOfferingRepository {
  Future<ServiceOffering?> getById(String id);
  Future<List<ServiceOffering>> getByProfileId(String profileId);
  Future<void> save(ServiceOffering offering);
}
