import 'package:dharma_kendra/domain/services/entities/service_provider.dart';

abstract class ServiceProviderRepository {
  Future<ServiceProvider?> getByUserId(String userId);
  Future<void> save(ServiceProvider provider);
}
