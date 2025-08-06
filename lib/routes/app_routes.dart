import 'package:get/get.dart';
import 'package:happy_click/modules/home/opening_page.dart';
import 'package:happy_click/modules/home/home_screen.dart';
import 'package:happy_click/modules/profile/update_profile.dart';
import 'package:happy_click/modules/signup/signup_binding.dart';
import 'package:happy_click/modules/signup/signup_page.dart';
import 'package:happy_click/view/cart_page.dart';
import 'package:happy_click/view/check_out_page.dart';
import 'package:happy_click/view/discount_page.dart';
import 'package:happy_click/view/home_screen.dart';
import 'package:happy_click/view/order_page.dart';
import 'package:happy_click/view/specific_products.dart';
import 'package:happy_click/view/view_product.dart';

import '../modules/login/login_binding.dart';
import '../modules/login/login_page.dart';
import '../view/profile_page.dart';
import 'app_pages.dart';

class AppPages {
  static final List<GetPage> pages = [
    GetPage(
      name: AppRoutes.signupPage,
      page: () => SignupPage(),
      binding: SignupBinding(),
    ),
    GetPage(
      name: AppRoutes.loginPage,
      page: () => LoginPage(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.homePage,
      page: () => HomeScreen(),
      // binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.openingScreen,
      page: () => OpeningPage(),
      // binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.specificScreen,
      page: () => SpecificProducts(),
      // binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.homeScreen,
      page: () => HomePage(),
      // binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.cartPage,
      page: () => CartPage(),
      // binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.profilePage,
      page: () => ProfilePage(),
      // binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.discountPage,
      page: () => DiscountPage(),
      // binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.profileUpdatePage,
      page: () => UpdateProfileView(),
      // binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.viewProductPage,
      page: () => ViewProduct(),
      // binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.viewOrderPage,
      page: () => ViewOrderPage(),
      // binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.checkOutPage,
      page: () => CheckoutPage(),
      // binding: LoginBinding(),
    ),
  ];
}
