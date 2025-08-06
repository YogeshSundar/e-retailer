import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:happy_click/routes/app_pages.dart';
import '../controller/cart_controller.dart';
import '../controller/check_out_controller.dart';
import '../controller/user_controller.dart';

class CheckoutPage extends StatelessWidget {
  final CheckoutController controller = Get.put(CheckoutController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Checkout",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        ),
        scrolledUnderElevation: 0,
        forceMaterialTransparency: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDeliveryDetails(),
                SizedBox(height: 20),
                _buildCouponSection(context),
                SizedBox(height: 10),
                Divider(),
                SizedBox(height: 10),
                _buildOrderSummary(),
              ],
            ),
          ),
        );
      }),
      bottomNavigationBar: _buildPayButton(),
    );
  }

  Widget _buildDeliveryDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Delivery Details",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
        ),
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Obx(() {
            final user = Get.find<UserController>();
            return Row(
              children: [
                SizedBox(
                  width: Get.width * 0.65,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.user.value?.name ?? 'No name',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(user.user.value?.email ?? 'No email'),
                      Text(user.user.value?.address ?? 'No address'),
                      Text(user.user.value?.phone ?? 'No phone'),
                    ],
                  ),
                ),
                Spacer(),
                IconButton(
                  onPressed: () => Get.toNamed(AppRoutes.profileUpdatePage),
                  icon: Icon(Icons.edit_outlined),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }

  Widget _buildCouponSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Have a coupon?"),
        SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width/2,
              child: TextFormField(
                textCapitalization: TextCapitalization.characters,
                controller: controller.couponController,
                decoration: InputDecoration(
                  labelText: "Coupon Code",
                  labelStyle: TextStyle(color: Colors.grey),
                  hintText: "Enter Coupon for extra discount",
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.black26)
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade200,
                ),
              ),
            ),
            TextButton(
              onPressed: controller.applyCoupon,
              style: ButtonStyle(
                backgroundColor: MaterialStateProperty.all(Colors.orange),
              ),
              child: Padding(
                padding: const EdgeInsets.all(5.0),
                child: Text(
                  "Apply",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        Obx(
              () => controller.discountText.value.isEmpty
              ? SizedBox()
              : Text(controller.discountText.value),
        ),
      ],
    );
  }

  Widget _buildOrderSummary() {
    return Obx(() {
      final cart = Get.find<CartController>();
      final subtotal = cart.totalCost.value ?? 0.0;
      final discount = controller.discount.value ?? 0.0;
      final total = subtotal - discount;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Total Quantity of Products: ${cart.totalItems}",
            style: TextStyle(fontSize: 16),
          ),
          Text(
            "Sub Total: ₹ $subtotal",
            style: TextStyle(fontSize: 16),
          ),
          Divider(),
          Text(
            "Extra Discount: - ₹ $discount",
            style: TextStyle(fontSize: 16),
          ),
          Divider(),
          Text(
            "Total Payable: ₹ $total",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
        ],
      );
    });
  }

  Widget _buildPayButton() {
    return Obx(() {
      final cart = Get.find<CartController>();

      final subtotal = cart.totalCost.value ?? 0.0;
      final discount = controller.discount.value ?? 0.0;
      final total = subtotal - discount;
      print(total);

      return Container(
        height: 60,
        padding: const EdgeInsets.all(8.0),
        child: ElevatedButton(
          child: Text("Proceed to buy",style: TextStyle(fontSize: 16),),
          onPressed: () {
            if (total > 0) {
              print("stage1");
              print(total);
              controller.placeOrder(total.toString());
            } else {
              Get.snackbar("Error", "Invalid total amount");
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
          ),
        ),
      );
    });
  }
}