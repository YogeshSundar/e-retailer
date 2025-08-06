import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../model/order_model.dart';
import '../model/product_model.dart';

class ProductController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final RxList<ProductsModel> products = <ProductsModel>[].obs;
  final RxList<ProductsModel> categoryProducts = <ProductsModel>[].obs;
  final RxList<ProductsModel> searchResults = <ProductsModel>[].obs;

  final RxBool isLoading = true.obs;
  final RxString _currentCategory = ''.obs;

  StreamSubscription<QuerySnapshot>? _productsSubscription;

  @override
  void onInit() {
    super.onInit();
    debounce(_currentCategory, (_) => _fetchProducts(),
        time: const Duration(milliseconds: 300));
  }

  @override
  void onClose() {
    _productsSubscription?.cancel();
    super.onClose();
  }

  /// Initialize category for streaming
  void initialize(String category) {
    if (_currentCategory.value != category.toLowerCase()) {
      _currentCategory.value = category.toLowerCase();
    }
  }

  /// Search products by name
  void searchProducts(String query) {
    if (query.isEmpty) {
      clearSearch();
      return;
    }

    final results = categoryProducts.where((product) =>
        product.name!.toLowerCase().contains(query.toLowerCase())).toList();

    searchResults.assignAll(results);
  }

  /// Clear search and reset to category products
  void clearSearch() {
    searchResults.assignAll(categoryProducts);
  }

  /// Fetch products once for a specific category
  Future<void> fetchProductsByCategory(String category) async {
    try {
      isLoading(true);
      final snapshot = await _firestore
          .collection('shop_products')
          .where("role",isEqualTo: "retailer")
          .where('category', isEqualTo: category.toLowerCase())
          .get();
print(snapshot.size);
      categoryProducts.value = ProductsModel.fromJsonList(snapshot.docs);
      searchResults.assignAll(categoryProducts);
    } catch (e) {
      Get.snackbar("Error", "Failed to fetch products: ${e.toString()}");
    } finally {
      isLoading(false);
    }
  }

  /// Realtime listener (optional use)
  void _fetchProducts() async {
    try {
      isLoading.value = true;
      _productsSubscription?.cancel();

      _productsSubscription = _firestore
          .collection("shop_products")
          .where("role",isEqualTo: "retailer")
          .where("category", isEqualTo: _currentCategory.value)
          .snapshots()
          .listen((snapshot) {
        products.value = ProductsModel.fromJsonList(snapshot.docs);
        categoryProducts.assignAll(products);
        searchResults.assignAll(products);
      }, onError: (error) {
        Get.snackbar("Error", "Failed to load products: ${error.toString()}");
      });
    } finally {
      isLoading.value = false;
    }
  }

  /// Optional: Coupon verification logic
  Future<Map<String, dynamic>?> verifyCoupon(String code) async {
    final snapshot = await _firestore
        .collection('shop_coupons')
        .where('code', isEqualTo: code)
        .limit(1)
        .get();

    return snapshot.docs.isEmpty ? null : snapshot.docs.first.data();
  }
}
