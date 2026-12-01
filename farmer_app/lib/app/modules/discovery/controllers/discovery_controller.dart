import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../../../data/services/database_service.dart';
import '../../../data/services/realtime_communication_service.dart';
import '../../../data/services/cache_service.dart';
import '../../../data/repositories/temple_repository.dart';
import '../../sacred/controllers/sacred_controller.dart';
import '../views/institution_preview_sheet.dart';
import '../views/widgets/sacred_marker_widget.dart';
import '../../../core/utils/sanskrit_transliteration.dart';
import 'package:geolocator/geolocator.dart';

class DiscoveryController extends GetxController {
  final MapController mapController = MapController();
  late final DatabaseService _db;
  late final CacheService _cache;
  late final RealtimeCommunicationService _realtime;

  final markers = <Marker>[].obs;
  final institutions = <Map<String, dynamic>>[].obs;
  final searchResults = <Map<String, dynamic>>[].obs;
  final searchQuery = ''.obs;
  final selectedInstitution = Rx<Map<String, dynamic>?>(null);
  final currentJourney = 'local_journey'.obs;
  final isLoading = false.obs;
  final isSearching = false.obs;
  final searchHistory = <String>[].obs;

  final isOffline = false.obs;

  // Debounce timer for search
  Timer? _searchDebounceTimer;
  static const _debounceMs = 300;
  static const _minQueryLength = 2;

  List<Map<String, dynamic>> get nearbyInstitutions => institutions;

  @override
  void onInit() {
    super.onInit();
    _db = DatabaseService.to;
    _cache = CacheService.to;
    _realtime = RealtimeCommunicationService.to;
    _loadSearchHistory();
    fetchInstitutions();
    _setupRealtimeListeners();
  }

  @override
  void onClose() {
    _searchDebounceTimer?.cancel();
    super.onClose();
  }

  void _setupRealtimeListeners() {
    ever(_realtime.sacredTimeStatus, (_) => _updateMarkers());
    ever(_realtime.presenceData, (_) => _updateBuddyMarkers());
  }

  Future<void> fetchInstitutions() async {
    isLoading.value = true;
    try {
      double? lat;
      double? lng;
      try {
        final sacredController = Get.find<SacredController>();
        final pos = sacredController.currentPosition.value;
        if (pos != null) {
          lat = pos.latitude;
          lng = pos.longitude;
        }
      } catch (_) {
        bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (serviceEnabled) {
          LocationPermission permission = await Geolocator.checkPermission();
          if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
            final pos = await Geolocator.getCurrentPosition();
            lat = pos.latitude;
            lng = pos.longitude;
          }
        }
      }

      final fetchedTemples = await TempleRepository().getAllTemples(lat: lat, lng: lng);
      institutions.value = fetchedTemples;
      isOffline.value = fetchedTemples.isEmpty && _db.lastError != null;
      _buildMarkers();
    } catch (e) {
      debugPrint('Error fetching institutions: $e');
      isOffline.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  void _buildMarkers() {
    markers.value = institutions.map((inst) {
      final lat = (inst['lat'] as num?)?.toDouble() ?? 0.0;
      final lng = (inst['lng'] as num?)?.toDouble() ?? (inst['lon'] as num?)?.toDouble() ?? 0.0;
      final uid = inst['uid']?.toString() ?? inst['id']?.toString() ?? '';
      return Marker(
        point: LatLng(lat, lng),
        width: 80,
        height: 80,
        child: GestureDetector(
          onTap: () => selectedInstitution.value = inst,
          child: SacredMarkerWidget(institutionId: uid, type: inst['type']?.toString() ?? 'temple'),
        ),
      );
    }).toList();
  }

  // ── Search with debounce, cache, and history ──

  void search(String query) {
    final trimmed = query.trim();
    searchQuery.value = trimmed;

    if (trimmed.isEmpty) {
      _searchDebounceTimer?.cancel();
      searchResults.clear();
      isSearching.value = false;
      return;
    }

    // Don't trigger search for queries shorter than min length
    if (trimmed.length < _minQueryLength) {
      return;
    }

    // Debounce: cancel previous timer, start new one
    _searchDebounceTimer?.cancel();
    _searchDebounceTimer = Timer(const Duration(milliseconds: _debounceMs), () {
      _performSearch(trimmed);
    });
  }

  Future<void> _performSearch(String query) async {
    // Check cache first
    final cacheKey = 'search_${query.toLowerCase()}';
    final cached = _cache.get<List<dynamic>>(cacheKey);
    if (cached != null && cached.isNotEmpty) {
      searchResults.value = cached.cast<Map<String, dynamic>>();
      isSearching.value = false;
      isOffline.value = false;
      return;
    }

    isSearching.value = true;
    try {
      final results = await _dbSearch(query);
      
      // Cache results for 5 minutes
      await _cache.set(cacheKey, results, ttl: const Duration(minutes: 5));
      
      searchResults.value = results;
      isOffline.value = results.isEmpty && _db.lastError != null;
      _addToHistory(query);
    } catch (e) {
      debugPrint('Search error: $e');
      searchResults.clear();
      isOffline.value = true;
    } finally {
      isSearching.value = false;
    }
  }

  Future<List<Map<String, dynamic>>> _dbSearch(String query) async {
    final expanded = SanskritTransliteration.expandQuery(query);
    final regexPattern = expanded.map((e) => RegExp.escape(e)).join('|');
    final regExp = RegExp(regexPattern, caseSensitive: false);

    final repoTemples = await TempleRepository().getAllTemples();

    final matched = <Map<String, dynamic>>[];
    final addedUids = <String>{};

    void checkAndAdd(Map<String, dynamic> item) {
      final uid = item['uid']?.toString() ?? item['id']?.toString() ?? '';
      if (uid.isEmpty || addedUids.contains(uid)) return;

      final name = item['name']?.toString() ?? item['canonical_name']?.toString() ?? '';
      final deity = item['deity']?.toString() ?? item['deity_supreme']?.toString() ?? '';
      final type = item['type']?.toString() ?? item['temple_type']?.toString() ?? '';
      final city = item['city']?.toString() ?? item['city_town']?.toString() ?? '';
      final state = item['state']?.toString() ?? item['state_province']?.toString() ?? '';
      final desc = item['description']?.toString() ?? '';

      final isMatch = regExp.hasMatch(name) ||
          regExp.hasMatch(deity) ||
          regExp.hasMatch(type) ||
          regExp.hasMatch(city) ||
          regExp.hasMatch(state) ||
          regExp.hasMatch(desc);

      if (isMatch) {
        addedUids.add(uid);
        final addressParts = [if (city.isNotEmpty) city, if (state.isNotEmpty) state];
        matched.add({
          'id': uid,
          'uid': uid,
          'name': name.isNotEmpty ? name : 'Temple',
          'type': type.isNotEmpty ? type : 'temple',
          'lat': (item['lat'] as num?)?.toDouble() ?? (item['latitude'] as num?)?.toDouble(),
          'lng': (item['lng'] as num?)?.toDouble() ?? (item['lon'] as num?)?.toDouble() ?? (item['longitude'] as num?)?.toDouble(),
          'city': city,
          'state': state,
          'address': addressParts.join(', '),
          'description': desc,
          'deity': deity.isNotEmpty ? deity : 'Deity',
          'imageUrl': item['imageUrl']?.toString() ?? 'https://images.unsplash.com/photo-1544735716-392fe2489ffa?q=80&w=600&auto=format&fit=crop',
        });
      }
    }

    for (final t in repoTemples) {
      checkAndAdd(t);
    }

    for (final inst in institutions) {
      checkAndAdd(inst);
    }

    // Try fetching additional matches from DB if available
    try {
      final coreResult = await _db.crudGet('temple_core', limit: 100);
      final geoResult = await _db.crudGet('geo_sacred_location', limit: 100);

      final Map<String, Map<String, dynamic>> geoMap = {};
      for (final r in geoResult) {
        final m = r.toColumnMap();
        final uid = m['temple_uid']?.toString() ?? '';
        if (uid.isNotEmpty) geoMap[uid] = m;
      }

      for (final row in coreResult) {
        final data = row.toColumnMap();
        final uid = data['temple_uid']?.toString() ?? '';
        final geo = geoMap[uid] ?? {};

        checkAndAdd({
          'id': uid,
          'uid': uid,
          'name': data['canonical_name']?.toString() ?? '',
          'type': data['temple_type']?.toString() ?? '',
          'lat': (geo['latitude'] as num?)?.toDouble(),
          'lng': (geo['longitude'] as num?)?.toDouble(),
          'city': geo['city_town']?.toString() ?? '',
          'state': geo['state_province']?.toString() ?? '',
          'description': data['text_chunk']?.toString() ?? '',
          'deity': data['deity_supreme']?.toString() ?? '',
        });
      }
    } catch (_) {}

    matched.sort((a, b) {
      final nameA = a['name'] as String;
      final nameB = b['name'] as String;
      final matchA = regExp.hasMatch(nameA) ? 0 : 1;
      final matchB = regExp.hasMatch(nameB) ? 0 : 1;
      if (matchA != matchB) return matchA.compareTo(matchB);
      return nameA.compareTo(nameB);
    });

    return matched.take(30).toList();
  }

  // ── Search History ──

  Future<void> _loadSearchHistory() async {
    final history = _cache.get<List<dynamic>>('search_history') ?? [];
    searchHistory.value = history.cast<String>().take(10).toList();
  }

  void _addToHistory(String query) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty || trimmed.length < _minQueryLength) return;

    // Remove if already exists
    searchHistory.removeWhere((q) => q.toLowerCase() == trimmed);
    
    // Add to front
    searchHistory.insert(0, trimmed);
    
    // Limit to 10
    if (searchHistory.length > 10) {
      searchHistory.removeRange(10, searchHistory.length);
    }

    // Persist
    _cache.set('search_history', searchHistory.toList());
  }

  void clearHistory() {
    searchHistory.clear();
    _cache.remove('search_history');
  }

  void removeFromHistory(String query) {
    searchHistory.removeWhere((q) => q.toLowerCase() == query.toLowerCase());
    _cache.set('search_history', searchHistory.toList());
  }

  // ── Navigation ──

  void _updateMarkers() {
    markers.refresh();
  }

  void _updateBuddyMarkers() {
    // Implementation for buddy clusters
  }

  void setJourney(String journey) {
    currentJourney.value = journey;
  }

  void navigateToInstitution(Map<String, dynamic> item) {
    selectedInstitution.value = item;
    try {
      final sacredController = Get.find<SacredController>();
      final lat = (item['lat'] as num?)?.toDouble() ?? (item['latitude'] as num?)?.toDouble();
      final lng = (item['lon'] as num?)?.toDouble() ?? (item['lng'] as num?)?.toDouble() ?? (item['longitude'] as num?)?.toDouble();
      if (lat != null && lng != null) {
        sacredController.mapController.move(LatLng(lat, lng), 15.0);
      }
      final uid = item['uid']?.toString() ?? item['id']?.toString() ?? '';
      if (uid.isNotEmpty) {
        final exists = sacredController.temples.any((t) {
          final tId = t['uid']?.toString() ?? t['id']?.toString() ?? '';
          return tId == uid;
        });
        if (!exists) {
          final normalizedItem = {
            ...item,
            if (item['lat'] == null && lat != null) 'lat': lat,
            if (item['lng'] == null && lng != null) 'lng': lng,
          };
          sacredController.temples.add(normalizedItem);
        }

        InstitutionPreviewSheet.show(item, templeUid: uid);
      }
    } catch (e) {
      debugPrint('Error navigating to institution: $e');
    }
  }
}