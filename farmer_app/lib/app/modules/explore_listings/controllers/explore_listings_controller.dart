import 'package:get/get.dart';
import '../../../data/repositories/temple_repository.dart';
import '../../../core/utils/sanskrit_transliteration.dart';

class ExploreListingsController extends GetxController {
  final _repository = TempleRepository();

  final temples = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;
  final searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchTemples();
  }

  Future<void> fetchTemples() async {
    isLoading.value = true;
    try {
      temples.value = await _repository.getAllTemples();
    } finally {
      isLoading.value = false;
    }
  }

  List<Map<String, dynamic>> get filteredTemples {
    if (searchQuery.isEmpty) return temples;
    return temples.where((t) {
      final name = t['name']?.toString() ?? '';
      final city = t['city']?.toString() ?? '';
      final query = searchQuery.value;
      return SanskritTransliteration.matches(name, query) ||
             SanskritTransliteration.matches(city, query);
    }).toList();
  }
}
