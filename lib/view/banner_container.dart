import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:happy_click/routes/app_pages.dart';

class BannerContainer extends StatelessWidget {
  final String image;
  final String category;

  const BannerContainer({
    super.key,
    required this.image,
    required this.category
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        print(category);
        Get.toNamed(
          AppRoutes.specificScreen,
          arguments: {"name": category},
        );
      },
      // onTap: () => Get.toNamed(
      //   "/specific",
      //   arguments: {"name": category},
      // ),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        height: 200,
        decoration: BoxDecoration(
            // borderRadius: BorderRadius.circular(10),
          image: DecorationImage(image: NetworkImage(image,),fit: BoxFit.cover,)
        ),
        // child: Image.network(
        //   image,
        //   fit: BoxFit.cover,
        // ),
      ),
    );
  }
}