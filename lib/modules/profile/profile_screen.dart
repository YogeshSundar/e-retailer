import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:happy_click/modules/profile/components/profile_pic.dart';
import 'package:happy_click/modules/profile/update_profile.dart';
import 'package:line_icons/line_icon.dart';

import '../../controller/auth_controller.dart';
import '../../controller/user_controller.dart';
import '../../routes/app_pages.dart';
import '../home/components/constants.dart';
import 'components/profile_menu.dart';

class ProfileScreen extends StatelessWidget {
  static String routeName = "/profile";

  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // final UserController userController = Get.find<UserController>();
    // final AuthController authController = Get.find<AuthController>();
    final UserController userController = Get.put(UserController());
    final AuthController authController = Get.put(AuthController());

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
      ),
      body: Obx(() => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            ProfilePic(),
            const SizedBox(height: 20),
            ProfileMenu(
              text: userController.user.value?.name ?? 'Guest User', // Safe null handling
              icon: "assets/icons/User Icon.svg",
              press: () => {
                Get.toNamed(AppRoutes.profileUpdatePage)
              // Navigator.push(context, MaterialPageRoute(builder: (context)=>UpdateProfileView()))

            },
            ),
            // _buildMenuButton(
            //   icon: LineIcon.truck(),
            //   text: "My Orders",
            //   onPressed: () {
            //     Get.toNamed(
            //       AppRoutes.viewOrderPage,
            //     );
            //   },
            // ),
            _buildMenuButton(
              icon: LineIcon.gifts(),
              text: "Discounts",
              onPressed: () {
                Get.toNamed(
                  AppRoutes.discountPage,
                );
              },
            ),
            ProfileMenu(
              text: "Help Center",
              icon: "assets/icons/Question mark.svg",
              press: () => Get.snackbar(
                "Contact Us",
                "Mail us at ecommerce@shop.com",
                snackPosition: SnackPosition.BOTTOM,
              ),
            ),
            ProfileMenu(
              text: "Log Out",
              icon: "assets/icons/Log out.svg",
              press: () => authController.logout(),
            ),
          ],
        ),
      )),
    );
  }

  Widget _buildMenuButton({
    required Widget icon,
    required String text,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: TextButton(
        style: TextButton.styleFrom(
          foregroundColor: kPrimaryColor,
          padding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          backgroundColor: const Color(0xFFF5F6F9),
        ),
        onPressed: onPressed,
        child: Row(
          children: [
            icon,
            const SizedBox(width: 20),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios),
          ],
        ),
      ),
    );
  }
}