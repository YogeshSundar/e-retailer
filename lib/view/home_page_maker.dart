
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:happy_click/view/zone_container.dart';
import 'package:shimmer/shimmer.dart';

import '../controller/home_page_maker_controller.dart';
import 'banner_container.dart';

class HomePageMakerContainer extends StatelessWidget {
  HomePageMakerContainer({super.key});
  final controller = Get.put(HomePageMakerController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      print(controller.categories.length);
      print(controller.banners.length);
      if (controller.categoriesLoading.value || controller.bannersLoading.value) {
        return Shimmer(
          gradient: LinearGradient(colors: [Colors.grey.shade200, Colors.white]),
          child: Container(height: 400, width: double.infinity),
        );
      }

      if (controller.categories.isEmpty || controller.banners.isEmpty) {
        return const SizedBox();
      }

      return Column(
        children: [
          for (int i = 0; i < controller.minItemCount; i++)
            Column(
              children: [
                ZoneContainer(category: controller.categories[i].name.trim()),
                BannerContainer(
                  image: controller.banners[i].image,
                  category: controller.banners[i].category,
                ),
              ],
            ),
        ],
      );
    });
  }
}