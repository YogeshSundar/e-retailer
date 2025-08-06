import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:happy_click/controller/auth_controller.dart';
import 'package:happy_click/controller/user_controller.dart';

import '../../../routes/app_pages.dart';
import 'icon_btn_with_counter.dart';
import 'search_field.dart';

class HomeHeader extends StatefulWidget {
  const HomeHeader({Key? key}) : super(key: key);

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader> {
  // UserController userController = Get.find<UserController>();
  UserController userController = Get.put(UserController());
  bool _isHovered = false;
  bool _isTapped = false;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (userController.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (userController.user.value!.name.isEmpty) {
        return const Center(child: Text("No data available"));
      }
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () async {
                  setState(() => _isTapped = true);
                  await Future.delayed(const Duration(milliseconds: 150));
                  if (mounted) setState(() => _isTapped = false);
                  await Get.toNamed(AppRoutes.profileUpdatePage);
                },
                onTapDown: (_) => setState(() => _isTapped = true),
                onTapCancel: () => setState(() => _isTapped = false),
                onTapUp: (_) => setState(() => _isTapped = false),
                child: MouseRegion(
                  onEnter: (_) => setState(() => _isHovered = true),
                  onExit:
                      (_) => setState(() {
                    _isHovered = false;
                    _isTapped = false;
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    transform:
                    Matrix4.identity()..scale(
                      _isTapped
                          ? 0.95
                          : _isHovered
                          ? 1.02
                          : 1.0,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color:
                      _isHovered
                          ? Colors.grey.withOpacity(0.1)
                          : Colors.transparent,
                    ),
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      children: [
                        userController.user.value!.image == null ||
                            userController.user.value!.image == ''
                            ? AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          transform:
                          Matrix4.identity()
                            ..scale(_isHovered ? 1.1 : 1.0),
                          child: Image.asset(
                            'assets/images/logo.png',
                            width: 40,
                            height: 40,
                          ),
                        )
                            : AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          transform:
                          Matrix4.identity()
                            ..scale(_isHovered ? 1.1 : 1.0),
                          child: CircleAvatar(
                              backgroundImage: NetworkImage(userController.user.value!.image!)
                            // child: Image.network(
                            //   '${userController.user.value!.image}',
                            //   // width: 40,
                            //   // height: 40,
                            // ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userController.user.value?.name ?? "",
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            Text(
                              userController.user.value?.email ?? "",
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 20),
                        // const Spacer(),
                        AnimatedRotation(
                          duration: const Duration(milliseconds: 200),
                          turns: _isHovered ? 0.5 : 0,
                          child: Icon(
                            Icons.arrow_drop_down_sharp,
                            color: _isHovered ? Colors.blue : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // const Expanded(child: SearchField()),
            const SizedBox(width: 16),
            IconBtnWithCounter(
              svgSrc: "assets/icons/Cart Icon.svg",
              press: () {
                Get.toNamed(AppRoutes.viewOrderPage);
                // AuthController().logout();
              },
              // press: () => Navigator.pushNamed(context, CartScreen.routeName),
            ),
            // const SizedBox(width: 8),
            // IconBtnWithCounter(
            //   svgSrc: "assets/icons/Bell.svg",
            //   numOfitem: 3,
            //   press: () {},
            // ),
          ],
        ),
      );
    });
  }
}
