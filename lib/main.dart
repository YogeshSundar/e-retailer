import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:happy_click/controller/order_controller.dart';
import 'package:happy_click/controller/product_controller.dart';
import 'package:happy_click/controller/view_product_controller.dart';
import 'package:happy_click/routes/app_pages.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
 
import 'firebase_options.dart';
import 'modules/login/login_binding.dart';
import 'modules/login/login_page.dart';
import 'routes/app_routes.dart';
import 'themes/colors_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(await initializeApp());
}

Future<Widget> initializeApp() async {
  // Displaying the loading screen during initialization
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    home: FutureBuilder(
      future: _initializeAppLogic(),
      builder: (context, snapshot) {
        // Show loading spinner while waiting for future to complete
        if (snapshot.connectionState == ConnectionState.waiting) {
          return  Scaffold(
            body: Center(
                child: LoadingAnimationWidget.dotsTriangle(
                  // leftDotColor: const Color(0xFF1A1A3F),
                  // rightDotColor: const Color(0xFFEA3799),
                  size: 200, color: Colors.orange,
                ),)
            // body: Center(child: CircularProgressIndicator()), // Show loading spinner
          );
        }

        // Once the logic is done, return the appropriate app page
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('Error initializing the app')),
          );
        }

        // If user is authenticated, show app, otherwise show login page
        return snapshot.data ?? const SizedBox.shrink();
      },
    ),
  );
}

Future<Widget> _initializeAppLogic() async {
  User? user = FirebaseAuth.instance.currentUser;
  if (user != null) {
    String email = user.email ?? "";
    var snapshot = await FirebaseFirestore.instance
        .collection('shop_retailer')
        .where('email', isEqualTo: email)
        .get();
    if (snapshot.docs.isNotEmpty) {
      return MyApp(initialRoute: AppRoutes.openingScreen);
    } else {
      return MyApp(initialRoute: AppRoutes.loginPage);
    }
  } else {
    return MyApp(initialRoute: AppRoutes.loginPage);
  }
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  final Object? initialArguments;

  const MyApp({super.key, required this.initialRoute, this.initialArguments});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Happy Click Retailer',
      theme: ThemeData(
        fontFamily: GoogleFonts.lato().fontFamily,
      ).copyWith(
          colorScheme:
          ThemeData().colorScheme.copyWith(primary: ThemeColor.primary)),
      initialRoute: initialRoute,
      initialBinding: BindingsBuilder(() {
        // Get.lazyPut(() => AuthController());
        Get.lazyPut(() => ProductController());
        // Get.lazyPut(() => UserController());
        // Get.lazyPut(() => CartController());
        Get.lazyPut(() => ViewProductController());
        // Get.put(OrderController());
        // Get.lazyPut(() => OrderController()); // ✅ This ensures OrderController is always available
      }),
      getPages: AppPages.pages,
    );
  }
}
