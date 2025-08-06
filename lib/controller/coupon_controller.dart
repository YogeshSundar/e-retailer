import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../model/coupen_model.dart';

class CouponController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Observable list of coupons
  var coupons = <CouponModel>[].obs;
  var isLoading = true.obs;
  StreamSubscription<QuerySnapshot>? _couponsSubscription;

  @override
  void onInit() {
    _fetchDiscounts();
    _setupCouponsStream();
    super.onInit();
  }

  @override
  void onClose() {
    _couponsSubscription?.cancel();
    super.onClose();
  }

  void _fetchDiscounts() {
    isLoading(true);
    _couponsSubscription = _firestore
        .collection("shop_coupons")
        .orderBy("discount", descending: true)
        // .where("isActive", isEqualTo: true)
        .snapshots()
        .listen((snapshot) {
      coupons.value = CouponModel.fromJsonList(snapshot.docs);
      isLoading(false);
    }, onError: (error) {
      Get.snackbar("Error", "Failed to load discounts: $error");
      isLoading(false);
    });
  }

  // Set up real-time stream for coupons
  void _setupCouponsStream() {
    isLoading(true);
    _couponsSubscription = _firestore
        .collection("shop_coupons")
        .orderBy("discount", descending: true)
        .snapshots()
        .listen((querySnapshot) {
      coupons.value = CouponModel.fromJsonList(querySnapshot.docs);
      isLoading(false);
    }, onError: (error) {
      Get.snackbar("Error", "Failed to stream coupons: $error");
      isLoading(false);
    });
  }



  // Verify coupon code - now returns a stream
  Stream<CouponModel?> verifyCoupon(String code) {
    return _firestore
        .collection("shop_coupons")
        .where("code", isEqualTo: code)
        .snapshots()
        .map((querySnapshot) {
      if (querySnapshot.docs.isNotEmpty) {
        return CouponModel.fromJson(
          querySnapshot.docs.first.data(),
          querySnapshot.docs.first.id,
        );
      }
      return null;
    });
  }

  // Optional: Manual refresh if needed
  Future<void> refreshCoupons() async {
    isLoading(true);
    try {
      final querySnapshot = await _firestore
          .collection("shop_coupons")
          .orderBy("discount", descending: true)
          .get();
      coupons.value = CouponModel.fromJsonList(querySnapshot.docs);
    } catch (e) {
      Get.snackbar("Error", "Failed to refresh coupons: $e");
    } finally {
      isLoading(false);
    }
  }
}