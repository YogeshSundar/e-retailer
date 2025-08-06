import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:happy_click/routes/app_routes.dart';
import 'package:rive/rive.dart';

import '../../routes/app_pages.dart';

class SignupController extends GetxController {

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();

  var passwordInVisible = true.obs;
  var showLoading = false.obs;

  //* State Machine Input -> SMI Input bool to trigger actions
  SMIInput<bool>? trigSuccess;
  SMIInput<bool>? trigFail;

  //* SMI Bool for eyes
  SMIInput<bool>? isChecking;
  SMIInput<bool>? isHandsUp;

  //* SMI for numbers of chars in textfield
  SMIInput<double>? lookAtNumber;

  //* Art Board
  Artboard? artboard;

  //* State Machine Controller
  late StateMachineController? controller;

  FocusNode emailFocusNode = FocusNode();
  FocusNode passwordFocusNode = FocusNode();
  FocusNode nameFocusNode = FocusNode();

  @override
  void onInit() {
    emailFocusNode.addListener(emailFocus);
    passwordFocusNode.addListener(passwordFocus);
    nameFocusNode.addListener(nameFocus);
    super.onInit();
  }

  @override
  void onClose() {
    emailFocusNode.removeListener(emailFocus);
    nameFocusNode.removeListener(nameFocus);
    passwordFocusNode.removeListener(passwordFocus);
    super.onClose();
  }

  // Method to handle sign-up
  Future<void> signUp(String email, String password, String name) async {
    try {
      // Create user in Firebase Authentication
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Store user data in Firestore
      await _firestore.collection('shop_users').doc(userCredential.user!.uid).set({
        'email': email,
        'name': name,
        'id': userCredential.user!.uid,
        // 'createdAt': DateTime.now(),
        'address':'',
        'mobile': '',
        'image':''
      });
      // isLoggedIn.value = true;
      Get.offAllNamed(AppRoutes.homePage); // Navigate to home page after sign-up
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Sign Up Failed', e.message ?? 'An error occurred');
    }
  }

  void emailFocus() {
    isChecking?.change(emailFocusNode.hasFocus);
  }
  void nameFocus() {
    isChecking?.change(nameFocusNode.hasFocus);
  }

  void passwordFocus() {
    isHandsUp?.change(passwordFocusNode.hasFocus);
  }

  void happy_signup(String name,String email,String password) async {
    emailFocusNode.unfocus();
    nameFocusNode.unfocus();
    passwordFocusNode.unfocus();
    showLoading.value = true;
    //* delay by 2s
    await Future.delayed(
      const Duration(seconds: 2),
    );
    try {
      // Create user in Firebase Authentication
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Store user data in Firestore
      await _firestore.collection('shop_users').doc(userCredential.user!.uid).set({
        'email': email,
        'name': name,
        'id': userCredential.user!.uid,
        // 'createdAt': DateTime.now(),
        'address':'',
        'mobile': '',
        'image':''
      });
      trigSuccess?.change(true);
      Get.snackbar('Message', 'User Created Successfully...',backgroundColor: Colors.green,colorText: Colors.white);
      // isLoggedIn.value = true;
      Get.offAllNamed(AppRoutes.openingScreen);

      // Get.offAllNamed(AppRoutes.homePage); // Navigate to home page after sign-up
    } on FirebaseAuthException catch (e) {
      trigFail?.change(true);
      Get.snackbar('Sign Up Failed', e.message ?? 'An error occurred');
    }finally{
      showLoading.value = false;
    }




    // if (emailController.text == 'admin@gmail.com' &&
    //     passwordController.text == "admin")

    // else
  }
}
