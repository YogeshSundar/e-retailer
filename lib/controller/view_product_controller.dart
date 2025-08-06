import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:happy_click/routes/app_pages.dart';

import '../model/product_model.dart';
import 'cart_controller.dart';
class ViewProductController extends GetxController {
  final product = ProductsModel().obs;
  final isLoading = false.obs;
  final relatedProducts = <ProductsModel>[].obs;
  // final CartController cartController = Get.find<CartController>();
  final CartController cartController = Get.put(CartController());

  @override
  void onInit() {
    super.onInit();
    product.value = Get.arguments as ProductsModel;
    _fetchRelatedProducts();
    loadProduct(Get.arguments as ProductsModel);
  }

  void loadProduct(ProductsModel newProduct) {
    product.value = newProduct;
    _fetchRelatedProducts();
  }

  Future<void> _fetchRelatedProducts() async {
    try {
      // Example: Fetch products from same category
      final snapshot = await FirebaseFirestore.instance
          .collection('shop_products')
          .where('category', isEqualTo: product.value.category)
          .where("role",isEqualTo: "retailer")
          .limit(4)
          .get();

      relatedProducts.value = ProductsModel.fromJsonList(snapshot.docs)
          .where((p) => p.id != product.value.id) // Exclude current product
          .toList();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load related products');
    }
  }

  void addToCart() {
    isLoading.value = true;
    try {
      cartController.addToCart(product.value.id!);
      Get.snackbar(
        'Success',
        'Added to cart',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> buyNow() async {
    // isLoading.value = true;
    try {
      cartController.addToCart(product.value.id!);
     // Get.toNamed(AppRoutes.checkOutPage);
      await Future.delayed(Duration(seconds: 2));
      // Get.back();
     Get.toNamed(AppRoutes.cartPage);
      // Get.offNamed('/checkout');
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}