import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';
import '../services/database_service.dart';

class TempleRepository {
  final DatabaseService _db = DatabaseService.to;
  final _storage = GetStorage();
  static const String _cacheKey = 'temples_cache';

  Future<List<Map<String, dynamic>>> getAllTemples({double? lat, double? lng}) async {
    return _fetchAndCacheTemples(lat: lat, lng: lng);
  }

  Future<List<Map<String, dynamic>>> _fetchAndCacheTemples({double? lat, double? lng}) async {
    List<Map<String, dynamic>> temples = [];
    try {
      final coreResult = await _db.crudGet('temple_core', limit: 50);
      final geoResult = await _db.crudGet('geo_sacred_location', limit: 100);

      final Map<String, Map<String, dynamic>> geoMap = {};
      for (final r in geoResult) {
        final m = r.toColumnMap();
        final uid = m['temple_uid']?.toString() ?? '';
        if (uid.isNotEmpty) geoMap[uid] = m;
      }

      if (coreResult.isNotEmpty) {
        temples = coreResult.map((row) {
          final data = row.toColumnMap();
          final uid = data['temple_uid']?.toString() ?? '';
          final geo = geoMap[uid] ?? {};
          final tLat = (geo['latitude'] as num?)?.toDouble();
          final tLng = (geo['longitude'] as num?)?.toDouble();

          return {
            'id': uid,
            'uid': uid,
            'name': data['canonical_name']?.toString() ?? 'Temple',
            'type': data['temple_type']?.toString() ?? 'temple',
            'lat': tLat,
            'lng': tLng,
            'city': geo['city_town']?.toString() ?? '',
            'state': geo['state_province']?.toString() ?? '',
            'imageUrl': 'https://images.unsplash.com/photo-1544735716-392fe2489ffa?q=80&w=600&auto=format&fit=crop',
            'description': data['text_chunk']?.toString() ?? '',
            'deity': data['deity_supreme']?.toString() ?? 'Deity',
          };
        }).toList();
      }
    } catch (e) {
      debugPrint('Error fetching live temples from REST API: $e');
    }

    if (lat != null && lng != null && temples.isNotEmpty) {
      temples.sort((a, b) {
        final latA = (a['lat'] as num?)?.toDouble() ?? 0.0;
        final lngA = (a['lng'] as num?)?.toDouble() ?? 0.0;
        final latB = (b['lat'] as num?)?.toDouble() ?? 0.0;
        final lngB = (b['lng'] as num?)?.toDouble() ?? 0.0;
        final distA = (latA - lat) * (latA - lat) + (lngA - lng) * (lngA - lng);
        final distB = (latB - lat) * (latB - lat) + (lngB - lng) * (lngB - lng);
        return distA.compareTo(distB);
      });
    }

    if (temples.isNotEmpty) {
      await _storage.write(_cacheKey, temples);
    } else {
      final cached = _storage.read<List>(_cacheKey);
      if (cached != null && cached.isNotEmpty) {
        return cached.map((e) => Map<String, dynamic>.from(e)).toList();
      }
    }
    return temples;
  }

  Future<List<Map<String, dynamic>>> getLiveRituals(String templeUid) async {
    try {
      final result = await _db.crudGet('temple_core', queryParams: {'temple_uid': templeUid});

      if (result.isNotEmpty && result.first.toColumnMap()['rituals_list'] != null) {
        final rawJson = result.first.toColumnMap()['rituals_list'];
        final List<dynamic> ritualsList = rawJson is List ? rawJson : [];
        return ritualsList.map((r) {
          final map = r as Map<String, dynamic>;
          return {
            'time': map['time']?.toString() ?? '',
            'event': map['title']?.toString() ?? '',
            'status': 'Active',
            'description': map['desc']?.toString() ?? '',
          };
        }).toList();
      }
    } catch (e) {
      debugPrint('Error getting rituals: $e');
    }

    return [];
  }

  Future<Map<String, dynamic>?> getTempleDetails(String uid) async {
    try {
      final results = await Future.wait([
        _db.crudGet('temple_core', queryParams: {'temple_uid': uid}),
        _db.crudGet('geo_sacred_location', queryParams: {'temple_uid': uid}),
        _db.crudGet('religious_significance', queryParams: {'temple_uid': uid}),
        _db.crudGet('architecture_forensic', queryParams: {'temple_uid': uid}),
        _db.crudGet('trust_governance', queryParams: {'temple_uid': uid}),
        _db.crudGet('visitor_pilgrimage', queryParams: {'temple_uid': uid}),
        _db.crudGet('facilities_services', queryParams: {'temple_uid': uid}),
        _db.crudGet('media_assets', queryParams: {'temple_uid': uid, 'media_type': 'image'}, limit: 1),
      ]);

      final coreRows = results[0];
      if (coreRows.isNotEmpty) {
        final core = coreRows.first.toColumnMap();

        final geo = results[1].isNotEmpty ? results[1].first.toColumnMap() : {};
        final significance = results[2].isNotEmpty ? results[2].first.toColumnMap() : {};
        final architecture = results[3].isNotEmpty ? results[3].first.toColumnMap() : {};
        final trust = results[4].isNotEmpty ? results[4].first.toColumnMap() : {};
        final visitor = results[5].isNotEmpty ? results[5].first.toColumnMap() : {};
        final facilities = results[6].isNotEmpty ? results[6].first.toColumnMap() : {};
        final imageUrl = results[7].isNotEmpty ? (results[7].first.toColumnMap()['storage_url'] ?? results[7].first[0])?.toString() : null;

        final description = core['text_chunk']?.toString() ?? significance['miracle_legends']?.toString() ?? '';

        return {
          'name': core['canonical_name'] ?? 'Unknown Temple',
          'description': description,
          'deity': core['deity_supreme'] ?? core['deity_form'] ?? 'Deity',
          'tags': [
            if (significance['shakti_peeth'] == true) 'shaktipeeth',
            if (significance['jyotirlinga'] == true) 'jyotirling',
            if (significance['divya_desam'] == true) 'divyadesam',
            if (significance['char_dham_link'] == true) 'chardham',
          ],
          'city': geo['city_town'],
          'state': geo['state_province'],
          'lat': geo['latitude'],
          'lng': geo['longitude'],
          'materials': architecture['main_materials'] ?? 'Stone and Marble',
          'structural_notes': architecture['architectural_style'] ?? 'Traditional architecture.',
          'lineage': trust['lineage_parampara'] ?? 'Ancient Vedic Parampara',
          'imageUrl': imageUrl ?? 'https://images.unsplash.com/photo-1544735716-392fe2489ffa?q=80&w=600&auto=format&fit=crop',
          'website': trust['official_website'] ?? '',
          'phone': trust['contact_phone'] ?? '',
          'email': trust['contact_email'] ?? '',
          'accommodation': facilities['accommodation'] ?? '',
          'facilities': [
            if (facilities['annadanam'] == true) 'Annadanam',
            if (facilities['drinking_water'] == true) 'Drinking Water',
            if (facilities['lockers'] == true) 'Lockers',
          ].join(', '),
          'visitor_info': visitor['experiential_notes'] ?? '',
        };
      }
    } catch (e) {
      debugPrint('Error getting temple details from REST API: $e');
    }

    return null;
  }

  Future<List<Map<String, dynamic>>> getAssociatedPilgrimages(String templeUid) async {
    try {
      final packages = await _db.crudGet('travel_yatra_packages', queryParams: {'limit': '10'});
      return packages.map((p) {
        final col = p.toColumnMap();
        return {
          'name': col['title']?.toString() ?? '',
          'type': (int.tryParse(col['duration_days']?.toString() ?? '1') ?? 1) > 7 ? 'LONG' : 'SHORT',
          'status': 'ACTIVE',
        };
      }).toList();
    } catch (_) {
      return [];
    }
  }
}
