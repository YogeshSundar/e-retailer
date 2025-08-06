import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:happy_click/routes/app_pages.dart';
import 'package:happy_click/view/view_product.dart';
import 'package:shimmer/shimmer.dart';
import '../controller/product_controller.dart';
import '../model/product_model.dart';

class ZoneContainer extends StatelessWidget {
  final String category;
  const ZoneContainer({super.key, required this.category});

  @override
  Widget build(BuildContext context) {

    final ProductController controller = Get.put(
      ProductController(),
      tag: category, // Unique tag for each category
      permanent: false,
    );

    // Initialize controller after first render
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.initialize(category);
    });

    return Container(
      margin: const EdgeInsets.all(4),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        // color: Colors.orangeAccent.shade100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CategoryHeader(category: category),
          const SizedBox(height: 8),
          _ProductGrid(controller: controller),
        ],
      ),
    );
  }
}

class _CategoryHeader extends StatelessWidget {
  final String category;
  const _CategoryHeader({required this.category});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          Text(
            category.capitalizeFirst!,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
          const Spacer(),
          TextButton(onPressed: () => Get.toNamed(AppRoutes.specificScreen, arguments: {"name": category.trim()}), child: Text("see more >>",style: TextStyle(fontSize: 13,color: Colors.orangeAccent),))
          // IconButton(
          //   icon: const Icon(Icons.arrow_forward_ios_rounded, size: 20),
          //   onPressed: () => Get.toNamed("/specific", arguments: {"name": category}),
          // ),
        ],
      ),
    );
  }
}

class _ProductGrid extends StatelessWidget {
  final ProductController controller;
  const _ProductGrid({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return _ShimmerGrid();
      }

      if (controller.products.isEmpty) {
        return const _EmptyState();
      }

      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.75,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: controller.products.take(4).length,
        itemBuilder: (context, index) => _ProductItem(
          product: controller.products[index],
        ),
      );
    });
  }
}

class _ProductItem extends StatelessWidget {
  final ProductsModel product;
  const _ProductItem({required this.product});

  @override
  Widget build(BuildContext context) {
    print(product.name);
    return GestureDetector(

      // onTap: () => Get.toNamed("/view_product", arguments: product),
      onTap: () {
        // GetPage(
        //   name: AppRoutes.viewProductPage,
        //   arguments: product,
        //   page: () => ViewProduct(),
        //   transition: Transition.rightToLeft,
        //   // transitionDuration: const Duration(milliseconds: 300),
        // );
        Get.toNamed(AppRoutes.viewProductPage, arguments: product);
        },
        // Get.toNamed(AppRoutes.viewProductPage, arguments: product);},
      child: Container(
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
        BoxShadow(
        color: Colors.black.withOpacity(0.1),
        blurRadius: 4,
        offset: const Offset(0, 2),
        ),],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ProductImage(image: product.image!),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                _PriceInfo(
                  newPrice: product.newPrice!,
                  oldPrice: product.oldPrice!,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  final String image;
  const _ProductImage({required this.image});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.3,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
        child: Image.network(
          image,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const _ImageErrorState(),
          loadingBuilder: (_, child, progress) =>
          progress == null ? child : const _ImageLoader(),
        ),
      ),
    );
  }
}

class _PriceInfo extends StatelessWidget {
  final int newPrice;
  final int oldPrice;
  const _PriceInfo({required this.newPrice, required this.oldPrice});

  @override
  Widget build(BuildContext context) {
    final discount = ((oldPrice - newPrice) / oldPrice * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '₹$oldPrice',
              style: const TextStyle(
                fontSize: 12,
                decoration: TextDecoration.lineThrough,

                // color: HexColor('#4A3298').withOpacity(0.5),
                color: Colors.black26,
                // fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '₹$newPrice',
              style: const TextStyle(
                fontSize: 17,

                // color: HexColor('#4A3298').withOpacity(0.5),
                color: Colors.orangeAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        if (oldPrice > newPrice)
          Text(
            '${discount}% OFF',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
              // decoration: TextDecoration.lineThrough,
            ),
          ),
      ],
    );
  }
}

// Loading and Error States
class _ShimmerGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade200,
      highlightColor: Colors.white,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.75,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: 4,
        itemBuilder: (_, __) => Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 100,
      child: Center(
        child: Text(
          "No products available",
          style: TextStyle(color: Colors.grey),
        ),
      ),
    );
  }
}

class _ImageLoader extends StatelessWidget {
  const _ImageLoader();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Colors.grey,
      child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
    );
  }
}

class _ImageErrorState extends StatelessWidget {
  const _ImageErrorState();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Colors.grey,
      child: Center(child: Icon(Icons.error_outline, color: Colors.white)),
    );
  }
}