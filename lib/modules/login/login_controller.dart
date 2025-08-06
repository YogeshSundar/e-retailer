import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:happy_click/routes/app_pages.dart';
import 'package:rive/rive.dart';

class LoginController extends GetxController {

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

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

  @override
  void onInit() {
    emailFocusNode.addListener(emailFocus);
    passwordFocusNode.addListener(passwordFocus);
    super.onInit();
  }

  @override
  void onClose() {
    emailFocusNode.removeListener(emailFocus);
    passwordFocusNode.removeListener(passwordFocus);
    super.onClose();
  }

  Future<void> customerlogin(String email, String password) async {

    try {

      QuerySnapshot querySnapshot = await _firestore
          .collection('booking') // Use the correct collection name
          .where('customerEmail', isEqualTo: email)
          .where('status', isEqualTo: 'Delivered')
          .limit(1) // Limit to 1 result since chassis numbers are unique
          .get();

      if(querySnapshot.docs.isNotEmpty)
      {
        UserCredential userCredential = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        print(querySnapshot.docs.first.id);

        // isLoggedIn.value = true;
        Get.offAllNamed('/user-home',arguments: querySnapshot.docs.first.id);
      }else{
        Get.snackbar("Message", "unauthorised user...");
      }

      // Navigate to home page after login
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Login Failed', e.message ?? 'An error occurred');
    }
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
      await _firestore.collection('happy_users').doc(userCredential.user!.uid).set({
        'email': email,
        'name': name,
        'uid': userCredential.user!.uid,
        'createdAt': DateTime.now(),
        'address':'',
        'mobile': ''
      });
      // isLoggedIn.value = true;
      Get.offAllNamed('/home-screen'); // Navigate to home page after sign-up
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Sign Up Failed', e.message ?? 'An error occurred');
    }
  }

  void emailFocus() {
    isChecking?.change(emailFocusNode.hasFocus);
  }

  void passwordFocus() {
    isHandsUp?.change(passwordFocusNode.hasFocus);
  }

  void login(String email, String password) async {
    emailFocusNode.unfocus();
    passwordFocusNode.unfocus();
    showLoading.value = true;
    //* delay by 2s
    try {

      QuerySnapshot querySnapshot = await _firestore
          .collection('shop_retailer') // Use the correct collection name
          .where('email', isEqualTo: email)
          // .where('status', isEqualTo: 'Delivered')
          .limit(1) // Limit to 1 result since chassis numbers are unique
          .get();

      if(querySnapshot.docs.isNotEmpty)
      {
        await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        print(querySnapshot.docs.first.id);

        // isLoggedIn.value = true;
        Get.snackbar('Message', 'User Login Successfully...',backgroundColor: Colors.green,colorText: Colors.white);
        // Get.offAllNamed('/user-home',arguments: querySnapshot.docs.first.id);
        Get.offAllNamed(AppRoutes.openingScreen);
        trigSuccess?.change(true);
      }else{
        trigFail?.change(true);
        Get.snackbar("Message", "unauthorised user...");
      }

      // Navigate to home page after login
    } on FirebaseAuthException catch (e) {
      trigFail?.change(true);
      Get.snackbar('Login Failed', e.message ?? 'An error occurred');
    }finally{
      showLoading.value = false;
    }
    // await Future.delayed(
    //   const Duration(seconds: 2),
    // );



    //
    // if (emailController.text == 'admin@gmail.com' &&
    //     passwordController.text == "admin")
    //
    // else
    //
  }
}
