import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/services/event_aggregate_service.dart';
import 'package:dharma_kendra/domain/events/entities/event.dart';
import '../../auth/controllers/auth_controller.dart';

enum ViewMode { list, calendar }

class EventsController extends GetxController {
  final _aggregateService = EventAggregateService.to;

  final festivals = <Event>[].obs;
  final yatras = <Event>[].obs;
  final satsangs = <Event>[].obs;
  final retreats = <Event>[].obs;
  final myRegistrations = <Event>[].obs;

  final isLoading = false.obs;
  final error = Rxn<String>();

  final collapsedSections = <String, bool>{
    'festivals': false,
    'yatras': false,
    'satsangs': false,
    'retreats': false,
    'myRegistrations': false,
  }.obs;

  final satsangFilter = 'All'.obs;
  final viewMode = ViewMode.list.obs;

  static const satsangFilters = ['All', 'Online', 'Offline', 'Lectures'];

  @override
  void onInit() {
    super.onInit();
    fetchAll();
  }

  String _getUserId() {
    try {
      final user = Get.find<AuthController>().currentUser.value;
      if (user != null && user.id.isNotEmpty && user.id != '00000000-0000-0000-0000-000000000000') {
        return user.id;
      }
      final storage = GetStorage();
      final id = storage.read('user_id');
      if (id != null) return id.toString();
      return '1';
    } catch (_) {
      return '1';
    }
  }

  Future<void> fetchAll() async {
    isLoading.value = true;
    error.value = null;
    try {
      final userId = _getUserId();
      final results = await Future.wait([
        _aggregateService.getFestivals(),
        _aggregateService.getYatras(),
        _aggregateService.getSatsangs(),
        _aggregateService.getRetreats(),
        _aggregateService.getMyRegistrations(userId),
      ]);
      festivals.value = results[0];
      yatras.value = results[1];
      satsangs.value = results[2];
      retreats.value = results[3];
      myRegistrations.value = results[4];
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  List<Event> get filteredSatsangs {
    final filter = satsangFilter.value;
    if (filter == 'All') return satsangs;
    if (filter == 'Online') return satsangs.where((e) => e.eventType == 'virtual' || e.eventType == 'hybrid').toList();
    if (filter == 'Offline') return satsangs.where((e) => e.eventType == 'physical').toList();
    return satsangs;
  }

  void toggleSection(String section) {
    collapsedSections[section] = !(collapsedSections[section] ?? false);
  }

  void setSatsangFilter(String filter) {
    satsangFilter.value = filter;
  }

  void toggleViewMode() {
    viewMode.value = viewMode.value == ViewMode.list ? ViewMode.calendar : ViewMode.list;
  }

  Future<void> attendEvent(String eventId) async {
    try {
      final userId = _getUserId();
      await _aggregateService.registerForEvent(eventId, userId);
      Get.closeCurrentSnackbar();
      Get.snackbar(
        "Registered!",
        "You are registered for this event.",
        backgroundColor: AppColors.governmentBlue.withOpacity(0.9),
        colorText: Colors.white,
        icon: const Icon(Icons.check_circle, color: Colors.white),
      );
      await fetchAll();
    } catch (e) {
      Get.snackbar("Error", "Failed to register: $e");
    }
  }

  Set<String> getDatesWithEvents(DateTime month) {
    final all = [
      ...festivals,
      ...yatras,
      ...satsangs,
      ...retreats,
    ];
    return all
        .where((e) =>
            e.startTime.month == month.month &&
            e.startTime.year == month.year)
        .map((e) => e.startTime.day.toString())
        .toSet();
  }
}
