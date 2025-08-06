import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../model/category_model.dart';
import '../model/promo_banner_model.dart';


class HomePageMakerController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Categories
  var categories = <CategoriesModel>[].obs;
  var categoriesLoading = true.obs;
  StreamSubscription<QuerySnapshot>? _categoriesSubscription;

  // Banners
  var banners = <PromoBannersModel>[].obs;
  var bannersLoading = true.obs;
  StreamSubscription<QuerySnapshot>? _bannersSubscription;

  @override
  void onInit() {
    _setupCategoriesStream();
    _setupBannersStream();
    refreshAll();
    super.onInit();
  }

  @override
  void onClose() {
    _categoriesSubscription?.cancel();
    _bannersSubscription?.cancel();
    super.onClose();
  }

  void _setupCategoriesStream() {
    categoriesLoading(true);
    _categoriesSubscription = _firestore
        .collection("shop_categories")
        // .where("role",isEqualTo: "user")// Adjust collection name as needed
        .orderBy("priority", descending: true)
        .snapshots()
        .listen((querySnapshot) {
      categories.value = CategoriesModel.fromJsonList(querySnapshot.docs);
      categoriesLoading(false);
    }, onError: (error) {
      Get.snackbar("Error", "Failed to load categories: $error");
      categoriesLoading(false);
    });
  }

  void _setupBannersStream() {
    bannersLoading(true);
    _bannersSubscription = _firestore
        .collection("shop_banners")
        .where("role",isEqualTo: "retailer")// Adjust collection name as needed
        // .orderBy("priority", descending: true)
        .snapshots()
        .listen((querySnapshot) {
      banners.value = PromoBannersModel.fromJsonList(querySnapshot.docs);
      bannersLoading(false);
    }, onError: (error) {
      Get.snackbar("Error", "Failed to load banners: $error");
      bannersLoading(false);
    });
  }

  // Helper method to get the minimum count of items
  int get minItemCount => minCalculator(categories.length, banners.length);

  int minCalculator(int a, int b) => a > b ? b : a;

  Future<void> refreshAll() async {
    await refreshCategories();
    await refreshBanners();
  }

  Future<void> refreshCategories() async {
    categoriesLoading(true);
    try {
      final querySnapshot = await _firestore
          .collection("shop_categories")
          // .where("role",isEqualTo: "user")
          .orderBy("priority", descending: true)
          .get();
      categories.value = CategoriesModel.fromJsonList(querySnapshot.docs);
    } catch (e) {
      Get.snackbar("Error", "Failed to refresh categories: $e");
    } finally {
      categoriesLoading(false);
    }
  }

  Future<void> refreshBanners() async {
    bannersLoading(true);
    try {
      final querySnapshot = await _firestore
          .collection("shop_banners")
          .where("role",isEqualTo: "retailer")
          // .orderBy("priority", descending: true)
          .get();
      banners.value = PromoBannersModel.fromJsonList(querySnapshot.docs);
    } catch (e) {
      Get.snackbar("Error", "Failed to refresh banners: $e");
    } finally {
      bannersLoading(false);
    }
  }
}