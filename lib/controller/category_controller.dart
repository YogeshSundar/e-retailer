import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../model/category_model.dart';

class CategoryController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  var categories = <CategoriesModel>[].obs;
  var isLoading = true.obs;
  StreamSubscription<QuerySnapshot>? _categoriesSubscription;

  @override
  void onInit() {
    _setupCategoriesStream();
    super.onInit();
  }

  @override
  void onClose() {
    _categoriesSubscription?.cancel();
    super.onClose();
  }

  void _setupCategoriesStream() {
    isLoading(true);
    _categoriesSubscription = _firestore
        .collection("shop_categories")
        // .where("role",isEqualTo: "user")
        .orderBy("priority", descending: true)
        .snapshots()
        .listen((querySnapshot) {
      categories.value = CategoriesModel.fromJsonList(querySnapshot.docs);
      isLoading(false);
    }, onError: (error) {
      Get.snackbar("Error", "Failed to load categories: $error");
      isLoading(false);
    });
  }

  Future<void> refreshCategories() async {
    isLoading(true);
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
      isLoading(false);
    }
  }
}