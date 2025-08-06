import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../model/user_model.dart';

class UserController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final Rx<UserModel?> user = Rx<UserModel?>(null); // Changed to nullable
  final RxBool isLoading = false.obs;
  StreamSubscription<DocumentSnapshot>? _userStream;

  @override
  void onInit() {
    _startUserStream();
    super.onInit();
  }

  @override
  void onClose() {
    _userStream?.cancel();
    super.onClose();
  }

  // Stream user data
  void _startUserStream() {
    if (_auth.currentUser == null) return;

    isLoading.value = true;
    _userStream = _firestore
        .collection("shop_retailer")
        .doc(_auth.currentUser!.uid)
        .snapshots()
        .listen((snapshot) {
      user.value = snapshot.exists
          ? UserModel.fromJson(snapshot.data()!)
          : null; // Set to null instead of empty
      isLoading.value = false;
    }, onError: (error) {
      isLoading.value = false;
      Get.snackbar("Error", "Failed to stream user data");
    });
  }

  // Fetch user data once
  Future<void> fetchUser() async {
    if (_auth.currentUser == null) return;

    isLoading.value = true;
    try {
      final snapshot = await _firestore
          .collection("shop_retailer")
          .doc(_auth.currentUser!.uid)
          .get();

      user.value = snapshot.exists
          ? UserModel.fromJson(snapshot.data()!)
          : null; // Set to null instead of empty
    } catch (e) {
      Get.snackbar("Error", "Failed to fetch user data");
    } finally {
      isLoading.value = false;
    }
  }

  // Update user data
  Future<void> updateUser(Map<String, dynamic> data) async {
    if (_auth.currentUser == null) return;

    isLoading.value = true;
    try {
      await _firestore
          .collection("shop_retailer")
          .doc(_auth.currentUser!.uid)
          .update(data);
      await fetchUser(); // Refresh data
      Get.snackbar("Success", "Profile updated");
    } catch (e) {
      Get.snackbar("Error", "Failed to update profile");
    } finally {
      isLoading.value = false;
    }
  }
}