import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/cupertino.dart' as pw;
// import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:happy_click/controller/coupon_controller.dart';
import 'package:happy_click/controller/product_controller.dart';
import 'package:happy_click/controller/user_controller.dart';
import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
// import 'package:pdf/pdf.dart' as pw;
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'cart_controller.dart';
import 'order_controller.dart';

class CheckoutController extends GetxController {
  final CartController cartController = Get.find<CartController>();
  final UserController userController = Get.find<UserController>();
  final OrderController orderController = Get.find<OrderController>();
  final ProductController _couponController = Get.find<ProductController>();

  RxInt discount = 0.obs;
  RxString discountText = "".obs;
  TextEditingController couponController = TextEditingController();
  RxBool isLoading = false.obs;

  // calculateDiscount(int disPercent, int totalCost) {
  //   discount = ((disPercent * totalCost) ~/ 100) as RxInt;
  // }
  void calculateDiscount(int disPercent, int totalCost) {
    discount.value = (disPercent * totalCost) ~/ 100;
  }

  Future<void> applyCoupon() async {
    try {
      isLoading(true);
      final coupon = await _couponController.verifyCoupon(
          couponController.text.toUpperCase()
      );

      if (coupon != null && coupon.containsKey('discount')) {
        final discountPercent = coupon['discount'] as int;
        discountText.value =
        "A discount of $discountPercent% has been applied.";
        calculateDiscount(discountPercent, cartController.totalCost.value);
      } else {
        discountText.value = "Invalid or expired coupon code";
        discount.value = 0; // Reset discount if invalid
      }
    } catch (e) {
      Get.snackbar("Error", "Coupon verification failed");
      discountText.value = "Coupon verification failed";
    } finally {
      isLoading(false);
    }

    Future<void> _createPdf(List<dynamic> invoicelists, Map userDetails) async {
      var totalPrice = 0;
      for (int i = 0; i < invoicelists.length; i++) {
        totalPrice = invoicelists[i]['newPrice'] + totalPrice;
      }


      final pdf = pw.Document();

      // Pre-load images from URLs
      List<pw.MemoryImage?> loadedImages = await Future.wait(
        invoicelists.map((item) async {
          final imageUrl = item['image'];
          try {
            final response = await http.get(Uri.parse(imageUrl));
            if (response.statusCode == 200) {
              return pw.MemoryImage(response.bodyBytes);
            }
          } catch (e) {
            print("Error loading image: $e");
          }
          return null;
        }),
      );

      // Build PDF page
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (context) {
            return [
              pw.Text(
                'Purchase Report',
                style: pw.TextStyle(
                    fontSize: 24, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 20),
              pw.Column(
                  children: [
                    pw.SizedBox(height: 10),
                    pw.Row(
                        children: [
                          pw.Text("Name :", style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold, fontSize: 17)),
                          pw.Text("${userDetails['userName']}",
                              style: pw.TextStyle(fontSize: 17)),
                        ]
                    ),
                    pw.Row(
                        children: [
                          pw.Text("Email :", style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold, fontSize: 17)),
                          pw.Text("${userDetails['userEmail']}",
                              style: pw.TextStyle(fontSize: 17)),
                        ]
                    ),
                    pw.Row(
                        children: [
                          pw.Text("Address :", style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold, fontSize: 17,),),
                          pw.Text("${userDetails['userAddress']}",
                              style: pw.TextStyle(fontSize: 17)),
                        ]
                    ),
                    pw.Row(
                        children: [
                          pw.Text("Phone :", style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold, fontSize: 17)),
                          pw.Text("${userDetails['userPhone']}",
                              style: pw.TextStyle(fontSize: 17)),
                        ]
                    )

                  ]
              ),
              pw.SizedBox(height: 50),
              // Custom table with images
              pw.Table(
                // border: pw.TableBorder.all(color: PdfColors.grey),
                columnWidths: {
                  // 0: pw.FixedColumnWidth(40),
                  0: pw.FlexColumnWidth(),
                  1: pw.FixedColumnWidth(60),
                  2: pw.FixedColumnWidth(60),
                },
                children: [
                  // Table Header Row
                  pw.TableRow(
                    decoration: pw.BoxDecoration(color: PdfColors.grey300),
                    children: [

                      pw.Padding(
                          padding: pw.EdgeInsets.all(5),
                          child: pw.Text('Name',
                              style: pw.TextStyle(fontWeight: pw.FontWeight
                                  .bold))),
                      pw.Padding(
                          padding: pw.EdgeInsets.all(5),
                          child: pw.Text('Image',
                              style: pw.TextStyle(fontWeight: pw.FontWeight
                                  .bold))),

                      pw.Padding(
                          padding: pw.EdgeInsets.all(5),
                          child: pw.Text('Price',
                              style: pw.TextStyle(fontWeight: pw.FontWeight
                                  .bold))),
                      pw.Padding(
                          padding: pw.EdgeInsets.all(5),
                          child: pw.Text('Quantity',
                              style: pw.TextStyle(fontWeight: pw.FontWeight
                                  .bold))),
                    ],
                  ),

                  // Data Rows
                  for (int i = 0; i < invoicelists.length; i++)
                    pw.TableRow(
                      children: [

                        pw.Padding(
                            padding: pw.EdgeInsets.all(5),
                            child: pw.Text(invoicelists[i]['name'].toString())),
                        pw.Padding(
                          padding: pw.EdgeInsets.all(5),
                          child: loadedImages[i] != null
                              ? pw.Image(loadedImages[i]!,
                              width: 50, height: 50, fit: pw.BoxFit.cover)
                              : pw.Text('No Image'),
                        ),

                        pw.Padding(
                            padding: pw.EdgeInsets.all(5),
                            child: pw.Text(
                                invoicelists[i]['newPrice'].toString())),
                        pw.Padding(
                            padding: pw.EdgeInsets.all(5),
                            child: pw.Text(
                                invoicelists[i]['quantities'].toString())),
                      ],
                    ),
                ],
              ),

              pw.SizedBox(height: 30),
              // for (int i = 0; i < invoicelists.length; i++)
              pw.Row(
                  children: [
                    pw.Text("Total Product Quantity :", style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold, fontSize: 17)),
                    pw.Text("${userDetails['product']}",
                        style: pw.TextStyle(fontSize: 17)),
                  ]
              ),
              pw.Row(
                  children: [
                    pw.Text("Total Price :", style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold, fontSize: 17)),
                    pw.Text("${userDetails['total']}",
                        style: pw.TextStyle(fontSize: 17)),
                  ]
              )
            ];
          },
          // footer: (context) => pw.Column(
          //   children: [
          //     pw.Divider(),
          //     pw.Text('Address: Merul Badda, Anandanagor, Dhaka 1212'),
          //   ],
          // ),
        ),
      );

      // Share or print PDF
      await Printing.sharePdf(
        bytes: await pdf.save(),
        filename: 'invoice_report.pdf',
      );
    }

  }

  Future<void> generateInvoice(List<Map<String, dynamic>> products,
      Map<String, dynamic> userDetails) async {
    final pdf = pw.Document();

    // Pre-load images
    List<pw.MemoryImage?> loadedImages = await Future.wait(
      products.map((item) async {
        try {
          final response = await http.get(Uri.parse(item['image']));
          if (response.statusCode == 200) {
            return pw.MemoryImage(response.bodyBytes);
          }
        } catch (e) {
          print("Error loading image: $e");
        }
        return null;
      }),
    );

    // Build PDF
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) =>
        [
          pw.Text('Purchase Report',
              style: pw.TextStyle(
                  fontSize: 24, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 20),
          pw.Column(children: [
            pw.SizedBox(height: 10),
            pw.Row(children: [
              pw.Text("Name:", style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold, fontSize: 17)),
              pw.Text(
                  userDetails['userName'], style: pw.TextStyle(fontSize: 17)),
            ]),
            // ... other user details rows
          ]),
          pw.SizedBox(height: 50),
          pw.Table(
              columnWidths: {
                0: pw.FlexColumnWidth(),
                1: pw.FixedColumnWidth(60),
                2: pw.FixedColumnWidth(60),
              },
              children: [
                // Table header and rows
                pw.TableRow(
                    decoration: pw.BoxDecoration(color: PdfColors.grey300),
                    children: [
                      pw.Padding(
                          padding: pw.EdgeInsets.all(5),
                          child: pw.Text('Name', style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold))),
                      // ... other headers
                    ]),
                // Product rows
                for (int i = 0; i < products.length;)
                  pw.TableRow(children: [
                    pw.Padding(
                        padding: pw.EdgeInsets.all(5),
                        child: pw.Text(products[i]['name'].toString())),
                    // ... other product details
                  ]),
              ]),
          // Total rows
          pw.Row(children: [
            pw.Text("Total Product Quantity:",
                style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold, fontSize: 17)),
            pw.Text(userDetails['product'].toString(),
                style: pw.TextStyle(fontSize: 17)),
          ]),
          // ... other total rows
        ],
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'invoice_report.pdf',
    );
  }

  Future<void> placeOrder(String val) async {
    print("stage2");
    try {
      isLoading(true);

      // Initialize variables with default values
      double pro = 0.0;
      final cartController = Get.find<CartController>();
      final userController = Get.find<UserController>();
      final orderController = Get.find<OrderController>();

      // Validate required data
      if (userController.user.value == null) {
        throw Exception("User data is missing");
      }

      if (cartController.products.isEmpty || cartController.cartItems.isEmpty) {
        throw Exception("Cart is empty");
      }
      if(userController.user.value!.address =="" )
      {
        Get.snackbar("Error", "Enter the address",backgroundColor: Colors.red,colorText: Colors.white);
        return ;
      }
      if(userController.user.value!.phone =="" )
      {
        Get.snackbar("Error", "Enter the Phone Number",backgroundColor: Colors.red,colorText: Colors.white);
        return ;
      }

      // Prepare products list
      List<dynamic> l1 = [];
      List<Map<String, dynamic>> products = [];
      String totalProduct = cartController.totalItems.toString();
      String totalPrice = (cartController.totalCost.value ?? 0).toString();

      Map<String, dynamic> m1 = {
        'userName': userController.user.value!.name ?? 'N/A',
        'userEmail': userController.user.value!.email ?? 'N/A',
        'userAddress': userController.user.value!.address ?? 'N/A',
        'userPhone': userController.user.value!.phone ?? 'N/A',
        'product': cartController.totalItems,
        'total': cartController.totalCost.value ?? 0,
      };

      for (int i = 0; i < cartController.products.length; i++) {
        final product = cartController.products[i];
        final cartItem = cartController.cartItems[i];

        final productPrice = product.newPrice ?? 0;
        final quantity = cartItem.quantity;
        final totalProductPrice = productPrice * quantity;

        products.add({
          "id": product.id,
          "name": product.name ?? 'Unnamed Product',
          "image": product.image ?? '',
          "single_price": productPrice,
          "total_price": totalProductPrice,
          "quantity": quantity
        });

        pro += totalProductPrice;

        l1.add({
          'id': product.id,
          'name': product.name ?? 'Unnamed Product',
          'category': product.category ?? '',
          'maxQuantity': product.maxQuantity ?? 0,
          'description': product.description ?? '',
          'image': product.image ?? '',
          'newPrice': productPrice,
          'oldPrice': product.oldPrice ?? 0,
          'quantities': quantity
        });
      }

      // Create order data with null checks
      Map<String, dynamic> orderData = {
        "user_id": userController.user.value!.id,
        "name": userController.user.value!.name ?? 'N/A',
        "email": userController.user.value!.email ?? 'N/A',
        "address": userController.user.value!.address ?? 'N/A',
        "phone": userController.user.value!.phone ?? 'N/A',
        "discount": discount.value ?? 0,
        "total": (cartController.totalCost.value ?? 0) - (discount.value ?? 0),
        "products": products,
        "status": "IN_ORDER",
        "created_at": DateTime.now().millisecondsSinceEpoch
      };

      // Save order to database
      await orderController.createOrder(data: orderData);
      await cartController.emptyCart();
      await orderController.createPdf(l1, m1, val, totalProduct);

      Get.back();
      Get.snackbar(
        "Success",
        "Order placed successfully",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to place order: ${e.toString()}",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      rethrow;
    } finally {
      isLoading(false);
    }
  }



}
