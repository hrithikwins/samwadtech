import 'package:get/get.dart';
import '../../../data/repositories/commerce_repository.dart';

class SacredStoreController extends GetxController {
  final _repository = CommerceRepository();

  final products = <Map<String, dynamic>>[].obs;
  final categories = <String>[].obs;
  final selectedCategory = 'All'.obs;
  final cart = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    isLoading.value = true;
    try {
      final fetchedProducts = await _repository.getProducts();
      products.value = fetchedProducts;
      categories.value = [
        'All',
        ...fetchedProducts.map((p) => p['category'].toString()).toSet(),
      ];
    } finally {
      isLoading.value = false;
    }
  }

  void addToCart(Map<String, dynamic> product) {
    cart.add(product);
    Get.snackbar('Added to Cart', '${product['name']} added to your sacred basket.');
  }

  double get totalCartValue => cart.fold(0, (sum, item) => sum + (item['price'] as double));
}
