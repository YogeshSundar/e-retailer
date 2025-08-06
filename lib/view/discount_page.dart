// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../controller/coupon_controller.dart';
//
// class DiscountPage extends StatelessWidget {
//   DiscountPage({super.key});
//
//   final CouponController _controller = Get.put(CouponController());
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           "Discount Coupons",
//           style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
//         ),
//         scrolledUnderElevation: 0,
//         forceMaterialTransparency: true,
//       ),
//       body: SafeArea(  // Add SafeArea for better mobile layout
//         child: Padding(  // Add padding for better spacing
//           padding: const EdgeInsets.all(8.0),
//           child: Obx(() {
//             if (_controller.isLoading.value) {
//               return const Center(child: CircularProgressIndicator());
//             }
//
//             if (_controller.coupons.isEmpty) {
//               return const Center(
//                 child: Text(
//                   "No coupons available",
//                   style: TextStyle(fontSize: 18),
//                 ),
//               );
//             }
//
//             return ListView.builder(
//               physics: const AlwaysScrollableScrollPhysics(),  // Ensure scrollable
//               itemCount: _controller.coupons.length,
//               itemBuilder: (context, index) {
//                 final coupon = _controller.coupons[index];
//                 return Card(  // Wrap with Card for better visual
//                   elevation: 2,
//                   margin: const EdgeInsets.symmetric(vertical: 4),
//                   child: ListTile(
//                     leading: const Icon(Icons.discount_outlined, color: Colors.blue),
//                     title: Text(
//                       coupon.code,
//                       style: const TextStyle(fontWeight: FontWeight.bold),
//                     ),
//                     subtitle: Text(coupon.desc),
//                     trailing: Text(
//                       "${coupon.discount}% off",
//                       style: const TextStyle(
//                         color: Colors.green,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             );
//           }),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:happy_click/controller/coupon_controller.dart';
import 'package:vertical_card_pager/vertical_card_pager.dart';

class DiscountPage extends StatelessWidget {
  DiscountPage({super.key});

  final CouponController discountController = Get.put(CouponController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Discount Coupons",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        ),
        scrolledUnderElevation: 0,
        forceMaterialTransparency: true,
      ),
      body: Obx(() {
        if (discountController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (discountController.coupons.isEmpty) {
          return const Center(child: Text("No discounts available"));
        }

        return ListView.builder(
          itemCount: discountController.coupons.length,
          itemBuilder: (context, index) {
            final coupon = discountController.coupons[index];
            return Column(
              children: [
                // Expanded(
                //   child: Container(
                //     child: VerticalCardPager(
                //       titles: titles,
                //       // required
                //       images: images,
                //       // required
                //       textStyle: TextStyle(
                //         color: Colors.white,
                //         fontWeight: FontWeight.bold,
                //       ),
                //       // optional
                //       onPageChanged: (page) {
                //         // optional
                //       },
                //       onSelectedItem: (index) {
                //         // optional
                //       },
                //       initialPage: 0,
                //       // optional
                //       align: ALIGN.CENTER,
                //       // optional
                //       physics: ClampingScrollPhysics(), // optional
                //     ),
                //   ),
                // ),

                Container(
                  width: MediaQuery.of(context).size.width/1.1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                     // Colors.white12,
                     //  Colors.white24,
                      Colors.white,
                      Colors.white
                    ]),

                    borderRadius: BorderRadius.circular(20)
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ListTile(
                      leading: const Icon(Icons.discount_outlined, color: Colors.blue),
                      title: Text(
                        coupon.code,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(coupon.desc),
                      trailing: Text(
                        "${coupon.discount}% OFF",
                        style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 20,)
              ],
            );
          },
        );
      }),
    );
  }
}
