import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../model/promo_banner_model.dart';

class PromoController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Observable list of promos
  var promos = <PromoBannersModel>[].obs;
  var isLoading = true.obs;
  StreamSubscription? _promoSubscription;

  @override
  void onInit() {
    fetchPromos();
    setupPromoStream();
    super.onInit();
  }

  @override
  void onClose() {
    _promoSubscription?.cancel();
    super.onClose();
  }

  Future<void> fetchPromos() async {
    try {
      isLoading(true);
      final snapshot = await _firestore.collection("shop_promos").where("role", isEqualTo: "retailer").get();
      promos.value = PromoBannersModel.fromJsonList(snapshot.docs);
    } catch (e) {
      Get.snackbar("Error", "Failed to fetch promos");
    } finally {
      isLoading(false);
    }
  }

  void setupPromoStream() {
    _promoSubscription = _firestore
        .collection("shop_promos")
        .where("role", isEqualTo: "retailer")
        .snapshots()
        .listen((snapshot) {
      promos.value = PromoBannersModel.fromJsonList(snapshot.docs);
    }, onError: (error) {
      Get.snackbar("Error", "Failed to stream promos");
    });
  }
}
