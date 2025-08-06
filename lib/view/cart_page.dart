
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:happy_click/routes/app_pages.dart';

import '../controller/cart_controller.dart';
import 'cart_container.dart';

class CartPage extends StatefulWidget {
  CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final CartController cartController = Get.put(CartController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Your Cart",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        ),
        scrolledUnderElevation: 0,
        forceMaterialTransparency: true,
      ),
      body: Obx(() {
        if (cartController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
          // return const Center(child: Text(''));
        } else if (cartController.cartItems.isEmpty) {
          return const Center(child: Text("No items in cart"));
        } else if (cartController.products.isEmpty) {
          return const Center(child: Text("No items in cart"));
        } else {
          return ListView.builder(
            itemCount: cartController.cartItems.length,
            itemBuilder: (context, index) {
              final cartItem = cartController.cartItems[index];
              final product = cartController.products.firstWhere(
                    (p) => p.id == cartItem.productId,
              );

              return CartContainer(
                image: product.image!,
                name: product.name!,
                new_price: product.newPrice!.toDouble(),
                old_price: product.oldPrice!.toDouble(),
                maxQuantity: product.maxQuantity!,
                selectedQuantity: cartItem.quantity.toInt(),
                productId: product.id!,
                onQuantityChanged: (newQuantity) {
                  cartController.updateQuantity(product.id!, newQuantity);
                },
              );
            },
          );
        }
      }),
      bottomNavigationBar: Obx(() {
        if (cartController.cartItems.isEmpty) {
          return const SizedBox();
        } else {
          return Container(
            width: double.infinity,
            height: 60,
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Total : ₹${cartController.totalCost.value}",
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Get.toNamed(AppRoutes.checkOutPage);
                    // Get.toNamed("/checkout");
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text("Proceed to Checkout"),
                )
              ],
            ),
          );
        }
      }),
    );
  }
}