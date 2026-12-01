import 'package:dharma_kendra/domain/services/entities/service_profile.dart';

abstract class ServiceProfileRepository {
  Future<ServiceProfile?> getById(String id);
  Future<List<ServiceProfile>> getByUserId(String userId);
  Future<void> save(ServiceProfile profile);
}
