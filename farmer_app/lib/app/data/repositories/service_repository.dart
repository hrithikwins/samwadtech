import '../models/service_provider.dart';
import '../services/database_service.dart';

class ServiceRepository {
  final DatabaseService _db = DatabaseService.to;

  Future<List<ServiceProvider>> getProviders(ProviderType type) async {
    try {
      final role = type == ProviderType.pandit ? 'PANDIT' : 'ASTROLOGER';
      final users = await _db.crudGet(
        'dharma_users',
        queryParams: {'role': role},
        limit: 20,
      );

      final links = await _db.crudGet('provider_hub_links', limit: 50);
      final Map<String, String> linkMap = {};
      for (final l in links) {
        final m = l.toColumnMap();
        final pid = m['provider_id']?.toString() ?? '';
        final title = m['link_title']?.toString() ?? '';
        if (pid.isNotEmpty && title.isNotEmpty) linkMap[pid] = title;
      }

      if (users.isEmpty) {
        return [];
      }

      return users.map((row) {
        final m = row.toColumnMap();
        final id = m['id']?.toString() ?? '';
        final name = m['name']?.toString() ?? m['username']?.toString() ?? m['email']?.toString() ?? 'Provider';
        final repXp = int.tryParse(m['reputation_xp']?.toString() ?? '0') ?? 0;
        final photoUrl = m['avatar_url']?.toString() ?? m['photo_url']?.toString() ?? '';
        return ServiceProvider(
          id: id,
          name: name.contains('@') ? name.split('@')[0] : name,
          type: type,
          expertise: linkMap[id] ?? 'Vedic Traditions',
          rating: 4.5 + (repXp % 5) / 10,
          imageUrl: photoUrl,
          sampradaya: 'Sanatana Dharma',
        );
      }).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getSpecializedServices(String type) async {
    try {
      final result = await _db.crudGet(
        'yoga_ayurveda_services',
        queryParams: {'service_type': type},
        limit: 20,
      );

      return result
          .map(
            (row) {
              final m = row.toColumnMap();
              return {
                'id': m['id']?.toString() ?? '',
                'name': m['provider_name']?.toString() ?? '',
                'type': m['service_type']?.toString() ?? '',
                'expertise': m['expertise']?.toString() ?? '',
                'location': m['location_slug']?.toString() ?? 'Kashi',
                'imageUrl': m['image_url']?.toString() ?? '',
              };
            },
          )
          .toList();
    } catch (e) {
      return [];
    }
  }
}
