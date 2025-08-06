import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/view_product_controller.dart';
import '../routes/app_pages.dart';

class ViewProduct extends StatefulWidget {

  ViewProduct({super.key});

  @override
  State<ViewProduct> createState() => _ViewProductState();
}

class _ViewProductState extends State<ViewProduct> {
  // final ViewProductController _controller = Get.find<ViewProductController>();
   ViewProductController _controller = Get.put(ViewProductController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Product Details"),
        scrolledUnderElevation: 0,
        forceMaterialTransparency: true,
        // actions: [
        //   IconButton(
        //     icon: const Icon(Icons.search),
        //     onPressed: () => Get.toNamed('/search'),
        //   ),
        // ],
      ),
      body: Obx(() {
        final product = _controller.product.value;
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image
              Hero(
                tag: 'product-${product.id ?? 'unknown'}',
                child: Image.network(
                  product.image ?? '',
                  height: 300,
                  width: double.infinity,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const _ImageErrorState(),
                  loadingBuilder: (_, child, progress) =>
                  progress == null ? child : const _ImageLoader(),
                ),
              ),

              // Product Details
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name ?? 'No name available',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Price and Discount
                    Row(
                      children: [
                        if (product.oldPrice != null)
                          Text(
                            "₹${product.oldPrice}",
                            style: TextStyle(
                              fontSize: 16,
                              decoration: TextDecoration.lineThrough,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        if (product.oldPrice != null) const SizedBox(width: 8),
                        if (product.newPrice != null)
                          Text(
                            "₹${product.newPrice}",
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        if (product.newPrice != null && product.oldPrice != null)
                          const SizedBox(width: 8),
                        if (product.newPrice != null && product.oldPrice != null)
                          _PriceInfo(
                            newPrice: product.newPrice!,
                            oldPrice: product.oldPrice!,
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Stock Status
                    Text(
                      product.maxQuantity == null || product.maxQuantity == 0
                          ? "Out of Stock"
                          : "Only ${product.maxQuantity} left in stock",
                      style: TextStyle(
                        fontSize: 16,
                        color: (product.maxQuantity == null || product.maxQuantity == 0)
                            ? Colors.red
                            : Colors.green,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Description
                    const Text(
                      "Description",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product.description ?? 'No description available',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 24),

                    //Related Products
                    if (_controller.relatedProducts.isNotEmpty) ...[
                      const Text(
                        "You may also like",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 220,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _controller.relatedProducts.length,
                          itemBuilder: (context, index) {
                            final relatedProduct = _controller.relatedProducts[index];
                            return GestureDetector(

                              // onTap: (){
                              //   print("object");
                              // },
                              onTap: () {
                                print("object");
                                _controller.loadProduct(relatedProduct);
                                // setState(() {
                                //
                                //   // GetPage(
                                //   //   name: AppRoutes.viewProductPage,
                                //   //   page: () => ViewProduct(),
                                //   //   transition: Transition.rightToLeft,
                                //   //   transitionDuration: const Duration(milliseconds: 300),
                                //   // );
                                //   Get.back();
                                //   Get.toNamed(AppRoutes.viewProductPage,arguments: product);
                                //   // _controller = Get.put(ViewProductController());
                                // });

                                // Get.back();
                                // Navigator.pop(context);
                                // Get.back();
                              //   Get.toNamed(
                              //   AppRoutes.viewProductPage,
                              //   arguments: relatedProduct,
                              //     transition: Transition.rightToLeft,
                              // );
                                },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                margin: const EdgeInsets.only(right: 12),
                                width: 150,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _ProductImage(image: relatedProduct.image ?? ''),
                                    Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            relatedProduct.name ?? 'No name',
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '₹${relatedProduct.newPrice}',
                                            style: const TextStyle(
                                              // color: HexColor('#4A3298').withOpacity(0.5),
                                              color: Colors.orangeAccent,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          if (relatedProduct.newPrice != null &&
                                              relatedProduct.oldPrice != null)
                                            _PriceInfo(
                                              newPrice: relatedProduct.newPrice!,
                                              oldPrice: relatedProduct.oldPrice!,
                                            ),
                                        ],
                                      ),
                                    ),
                                    // _PriceInfo(
                                    //   newPrice: relatedProduct.newPrice!,
                                    //   oldPrice: relatedProduct.oldPrice!,
                                    // ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      }),
      bottomNavigationBar: Obx(() {
        final product = _controller.product.value;
        if (product.maxQuantity == null || product.maxQuantity == 0) {
          return const SizedBox();
        }

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _controller.isLoading.value ? null : _controller.addToCart,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _controller.isLoading.value
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("ADD TO CART"),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _controller.isLoading.value ? null : _controller.buyNow,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _controller.isLoading.value
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("BUY NOW"),
                ),
              ),
            ],
          ),
        );
      }),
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

class _PriceInfo extends StatelessWidget {
  final int newPrice;
  final int oldPrice;
  const _PriceInfo({required this.newPrice, required this.oldPrice});

  @override
  Widget build(BuildContext context) {
    if (oldPrice <= newPrice) return const SizedBox();
    final discount = ((oldPrice - newPrice) / oldPrice * 100).round();
    return Text(
      '$discount% OFF',
      style: TextStyle(
        color: Colors.grey.shade600,
        fontSize: 12,
      ),
    );
  }
}