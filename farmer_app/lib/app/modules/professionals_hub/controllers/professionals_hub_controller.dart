import 'package:get/get.dart';
import '../../../data/models/service_provider.dart';
import '../../../data/repositories/service_repository.dart';

class ProfessionalsHubController extends GetxController {
  final _serviceRepository = ServiceRepository();

  final categories = [
    'Astrologers',
    'Pandits',
    'Purohits',
    'Yoga Teachers',
    'Ayurvedacharyas',
    'Teachers',
    'Scholars',
    'Guides',
    'Counselors',
  ].obs;

  final locations = ['All', 'Kashi', 'Haridwar', 'Rishikesh', 'Mathura', 'Vrindavan'].obs;
  final traditions = ['All', 'Advaita', 'Vaishnava', 'Yoga', 'Ayurveda'].obs;
  final languages = ['All', 'Sanskrit', 'Hindi', 'English', 'Tamil', 'Telugu'].obs;

  final selectedCategory = 'Astrologers'.obs;
  final selectedLocation = 'All'.obs;
  final selectedTradition = 'All'.obs;
  final selectedLanguage = 'All'.obs;

  final providers = <ServiceProvider>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProviders();
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
    fetchProviders();
  }

  void selectLocation(String location) {
    selectedLocation.value = location;
    fetchProviders();
  }

  void selectTradition(String tradition) {
    selectedTradition.value = tradition;
    fetchProviders();
  }

  void selectLanguage(String language) {
    selectedLanguage.value = language;
    fetchProviders();
  }

  Future<void> fetchProviders() async {
    isLoading.value = true;
    try {
      // In a real implementation, we would filter by the selected category name
      // For now, mapping known types to ProviderType enum used by repository
      final category = selectedCategory.value.toLowerCase();
      ProviderType type;
      if (category.contains('pandit') || category.contains('purohit')) {
        type = ProviderType.pandit;
      } else {
        type = ProviderType.astrologer;
      }

      providers.value = await _serviceRepository.getProviders(type);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
