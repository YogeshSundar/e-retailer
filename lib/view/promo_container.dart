import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../controller/product_controller.dart';
import '../controller/promo_controller.dart';
import '../routes/app_pages.dart';

class PromoContainer extends StatelessWidget {
  PromoContainer({super.key});

  final PromoController _promoController = Get.put(PromoController());
  final ProductController _productController = Get.put(ProductController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (_promoController.isLoading.value) {
        return Shimmer(
          child: Container(height: 300, width: double.infinity),
          gradient: LinearGradient(colors: [Colors.grey.shade200, Colors.white]),
        );
      }

      if (_promoController.promos.isEmpty) {
        return const SizedBox();
      }

      return CarouselSlider(
        items: _promoController.promos.map((promo) => Container(
          margin: EdgeInsets.all(5.0),
          child: GestureDetector(
            onTap: (){
              Get.toNamed(
                AppRoutes.specificScreen,
                arguments: {"name": promo.category},
              );
              // final values = _productController.fetchProductsByCategory(category)
              //  final ProductController controller = Get.put(
              //    ProductController(),
              //    tag: promo.category, // Unique tag for each category
              //    permanent: false,
              //  );
              // Get.toNamed(AppRoutes.viewProductPage, arguments: controller.products);
            },
            // onTap: () => Get.toNamed("/specific", arguments: {"name": promo.category}),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12), // Clip the image to match border radius
              child: Container(
                decoration: BoxDecoration(
                  // border: Border.all(
                  //   color: Colors.deepPurple, // Blue border color
                  //   width: 2, // Border width
                  // ),
                  borderRadius: BorderRadius.circular(12), // Match border radius
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.network(
                        promo.image,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) =>
                            Container(color: Colors.grey[300]),
                      ),
                    ),
                    // Optional: Add text overlay
                    Positioned(
                      bottom: 20,
                      right: 20,
                      child: Text(
                        promo.title,
                        style: TextStyle(
                          color: Colors.white,
                          // color: Colors.blueAccent,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              color: Colors.black,
                              blurRadius: 10,
                              offset: Offset(2, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        )).toList(),
        options: CarouselOptions(
          aspectRatio: 20/9,
          autoPlay: true,
          // enlargeCenterPage: true,
          viewportFraction: 0.9, // Gives a peek at next/previous items
          scrollDirection: Axis.horizontal,
        ),
      );
    });
  }
}