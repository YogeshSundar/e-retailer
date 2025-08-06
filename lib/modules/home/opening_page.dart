import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:happy_click/view/cart_page.dart';
import 'package:happy_click/view/order_page.dart';
import 'package:line_icons/line_icons.dart';
import '../profile/profile_screen.dart';
import 'home_screen.dart';

class OpeningController extends GetxController {
  final RxInt selectedIndex = 0.obs;
  final List<Widget> pages = [
    HomePage(),
    CartPage(),
    ViewOrderPage(),
    ProfileScreen()
  ];

  void changePage(int index) {
    selectedIndex.value = index;
    // Add any additional logic needed when changing pages
  }
}

class OpeningPage extends StatelessWidget {
  OpeningPage({super.key});

  final OpeningController controller = Get.put(OpeningController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() => controller.pages[controller.selectedIndex.value]),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            blurRadius: 20,
            color: Colors.black.withOpacity(.1),
          )
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 8),
          child: GNav(
            rippleColor: Colors.grey[300]!,
            hoverColor: Colors.grey[100]!,
            gap: 8,
            activeColor: Colors.black,
            iconSize: 24,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            duration: const Duration(milliseconds: 400),
            tabBackgroundColor: Colors.grey[100]!,
            color: Colors.black,
            tabs: [
              const GButton(
                icon: LineIcons.home,
                text: 'Home',
              ),
              const GButton(
                icon: LineIcons.shoppingCart,
                text: 'Cart',
              ),
              GButton(
                icon: LineIcons.truck,
                text: 'Order',
              ),
              const GButton(
                icon: LineIcons.user,
                text: 'Profile',
              ),
            ],
            selectedIndex: controller.selectedIndex.value,
            onTabChange: controller.changePage,
          ),
        ),
      ),
    );
  }
}


class LikesPage extends StatelessWidget {
  const LikesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Likes Page'));
  }
}

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Search Page'));
  }
}
