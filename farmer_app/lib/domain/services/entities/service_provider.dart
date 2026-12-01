import 'package:dharma_kendra/domain/services/entities/service_profile.dart';

class ServiceProvider {
  final String userId;
  final List<ServiceProfile> profiles;

  const ServiceProvider({
    required this.userId,
    required this.profiles,
  });
}
