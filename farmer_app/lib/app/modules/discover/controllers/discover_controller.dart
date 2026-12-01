import 'package:get/get.dart';
import '../../../data/models/service_provider.dart';
import '../../../data/repositories/service_repository.dart';
import '../../../data/repositories/temple_repository.dart';

class DiscoverController extends GetxController {
  final _repository = TempleRepository();
  final _serviceRepository = ServiceRepository();

  final categories = [
    'temples',
    'ghats',
    'stays',
    'pandits',
    'astrologers',
    'yoga',
    'ayurveda',
    'tours',
    'ashrams',
  ].obs;
  final selectedCategory = 'temples'.obs;
  final temples = <Map<String, dynamic>>[].obs;
  final providers = <ServiceProvider>[].obs;
  final isLoading = false.obs;

  final sacredStoreProducts = <Map<String, dynamic>>[
    {
      'name': 'Ganga Jal - Gangotri Source',
      'category': 'RITUAL',
      'price': '251',
    },
    {
      'name': 'Brass Pancha Mukhi Diya',
      'category': 'ARTIFACT',
      'price': '899',
    },
    {
      'name': 'Sandalwood Incense (Pack of 3)',
      'category': 'SAMAGRI',
      'price': '199',
    },
    {
      'name': 'Rudraksha Mala (108 Beads)',
      'category': 'SACRED',
      'price': '450',
    },
  ].obs;

  @override
  void onInit() {
    super.onInit();
    fetchTemples();
  }

  Future<void> fetchTemples() async {
    isLoading.value = true;
    try {
      temples.value = await _repository.getAllTemples();
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
    if (category == 'pandits') {
      fetchProviders(ProviderType.pandit);
    } else if (category == 'astrologers') {
      fetchProviders(ProviderType.astrologer);
    } else {
      fetchTemples();
    }
  }

  Future<void> fetchProviders(ProviderType type) async {
    isLoading.value = true;
    try {
      providers.value = await _serviceRepository.getProviders(type);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
