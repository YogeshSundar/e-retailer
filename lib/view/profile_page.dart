import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:happy_click/routes/app_pages.dart';

import '../controller/auth_controller.dart';
import '../controller/user_controller.dart';
import '../modules/profile/update_profile.dart';

class ProfilePage extends StatelessWidget {
  ProfilePage({super.key});

  // final UserController userController = Get.find<UserController>();
  // final AuthController authController = Get.find<AuthController>();
  final UserController userController = Get.put(UserController());
  final AuthController authController = Get.put(AuthController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Profile",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        ),
        scrolledUnderElevation: 0,
        forceMaterialTransparency: true,
      ),
      body: Obx(() {
        if (userController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            Card(
              child: ListTile(
                title: Text(
                  userController.user.value?.name ?? "Guest User",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  userController.user.value?.email ?? "No email available",
                ),
                onTap: (){
                },
                // onTap: () => Get.toNamed("/update_profile"),
                trailing: const Icon(Icons.edit_outlined),
              ),
            ),
            const SizedBox(height: 20),
            _buildMenuItem(
              icon: Icons.local_shipping_outlined,
              title: "Orders",
              // onTap: () => Get.toNamed("/orders"),
              onTap: () => Get.toNamed(AppRoutes.checkOutPage),
            ),
            const Divider(thickness: 1, endIndent: 10, indent: 10),
            _buildMenuItem(
              icon: Icons.discount_outlined,
              title: "Discount & Offers",
              // onTap: () => Get.toNamed("/discount"),
              onTap: () => Get.toNamed(AppRoutes.discountPage),
            ),
            const Divider(thickness: 1, endIndent: 10, indent: 10),
            _buildMenuItem(
              icon: Icons.support_agent,
              title: "Help & Support",
              onTap: () => Get.snackbar(
                "Contact Us",
                "Mail us at ecommerce@shop.com",
                snackPosition: SnackPosition.BOTTOM,
              ),
            ),
            const Divider(thickness: 1, endIndent: 10, indent: 10),
            _buildMenuItem(
              icon: Icons.logout_outlined,
              title: "Logout",
              onTap: () async {
                await authController.logout();
                Get.offAllNamed("/login");
              },
            ),
          ],
        );
      }),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      title: Text(title),
      leading: Icon(icon),
      onTap: onTap,
    );
  }
}