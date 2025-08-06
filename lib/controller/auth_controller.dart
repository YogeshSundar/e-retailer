// lib/controllers/auth_controller.dart
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:happy_click/routes/app_pages.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Observable to track user authentication state
  var isLoggedIn = false.obs;


  Future<void> forgotPassword(String email) async {
    try {
      // Send a password reset email
      await _auth.sendPasswordResetEmail(email: email);

      // Show a success message
      Get.snackbar("Success", "Password reset email sent to $email");
    } on FirebaseAuthException catch (e) {
      // Handle errors
      Get.snackbar("Error", e.message ?? "Failed to send password reset email");
    }
  }

  // Method to handle logout (already implemented)
  Future<void> logout() async {
    await _auth.signOut();
    isLoggedIn.value = false;
    Get.offAllNamed(AppRoutes.loginPage); // Navigate to login page after logout
  }
}