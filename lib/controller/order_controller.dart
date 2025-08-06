import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../model/order_model.dart';
import 'package:http/http.dart' as http;

class OrderController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final userId = FirebaseAuth.instance.currentUser!.uid;

  final RxList<OrdersModel> orders = <OrdersModel>[].obs;
  final RxString statusFilter = "all".obs;
  final RxBool isLoading = false.obs;

  // Hover tracking variables
  final RxString hoveredOrderId = ''.obs;
  final RxString hoveredProductId = ''.obs;

  late StreamSubscription<QuerySnapshot> _ordersSubscription;

  @override
  void onInit() {
    super.onInit();
    _setupOrdersStream();
  }

  @override
  void onClose() {
    _ordersSubscription.cancel();
    super.onClose();
  }

  List<OrdersModel> searchOrdersByProductId(String query) {
    if (query.isEmpty) return orders;

    return orders.where((order) {
      return order.products.any((product) =>
          product.name.toLowerCase().contains(query.toLowerCase()));
    }).toList();
  }

  Future<void> createPdf(List<dynamic> invoicelists,Map userDetails,String totalPrice2,String totalProducts) async {


    var totalPrice = 0;
    for(int i=0;i<invoicelists.length;i++)
    {
      totalPrice =invoicelists[i]['newPrice']+totalPrice;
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
          final address = "${userDetails['userAddress']}";
          final splitIndex = address.length ~/ 2;
          final firstLine = address.substring(0, splitIndex);
          final secondLine = address.substring(splitIndex);
          return [
            pw.Text(
              'Purchase Report',
              style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 20),
            pw.Column(
                children: [
                  pw.SizedBox(height: 10),
                  pw.Row(
                      children: [
                        pw.Text("Name :",style:  pw.TextStyle(fontWeight: pw.FontWeight.bold,fontSize: 17)),
                        pw.Text("${userDetails['userName']}",style:  pw.TextStyle(fontSize: 17)),
                      ]
                  ),
                  pw.Row(
                      children: [
                        pw.Text("Email :",style:  pw.TextStyle(fontWeight: pw.FontWeight.bold,fontSize: 17)),
                        pw.Text("${userDetails['userEmail']}",style:  pw.TextStyle(fontSize: 17)),
                      ]
                  ),
                  // pw.Row(
                  //     children: [
                  //       pw.Text("Address :",style:  pw.TextStyle(fontWeight: pw.FontWeight.bold,fontSize: 17,)),
                  //       pw.Text("${userDetails['userAddress']}",style:  pw.TextStyle(fontSize: 17),maxLines: 2),
                  //     ]
                  // ),


                  pw.Row(
                      children: [
                        pw.Text("Phone :",style:  pw.TextStyle(fontWeight: pw.FontWeight.bold,fontSize: 17)),
                        pw.Text("${userDetails['userPhone']}",style:  pw.TextStyle(fontSize: 17)),
                      ]
                  ),
                  pw.Row(
                      children: [
                        pw.Text("Address :",style:  pw.TextStyle(fontWeight: pw.FontWeight.bold,fontSize: 17,)),
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(firstLine, style: pw.TextStyle(fontSize: 17)),
                            pw.Text(secondLine, style: pw.TextStyle(fontSize: 17)),
                          ],
                        ),
                      ]
                  ),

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
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    pw.Padding(
                        padding: pw.EdgeInsets.all(5),
                        child: pw.Text('Image',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),

                    pw.Padding(
                        padding: pw.EdgeInsets.all(5),
                        child: pw.Text('Price',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    pw.Padding(
                        padding: pw.EdgeInsets.all(5),
                        child: pw.Text('Quantity',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    pw.Padding(
                        padding: pw.EdgeInsets.all(5),
                        child: pw.Text('Total Price',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                  ],
                ),

                // Data Rows
                for (int i = 0; i < invoicelists.length; i++)
                  pw.TableRow(
                    children: [

                      pw.Padding(
                          padding: pw.EdgeInsets.all(7),
                          child: pw.Text(invoicelists[i]['name'].toString())),
                      pw.Padding(
                        padding: pw.EdgeInsets.all(7),
                        child: loadedImages[i] != null
                            ? pw.Image(loadedImages[i]!,
                            width: 50, height: 50, fit: pw.BoxFit.cover)
                            : pw.Text('No Image'),
                      ),

                      pw.Padding(
                          padding: pw.EdgeInsets.all(7),
                          child: pw.Text(
                              invoicelists[i]['newPrice'].toString())),
                      pw.Padding(
                          padding: pw.EdgeInsets.all(7),
                          child: pw.Text(
                              invoicelists[i]['quantities'].toString())),
                      pw.Padding(
                          padding: pw.EdgeInsets.all(7),
                          child: pw.Text((invoicelists[i]['quantities'] * invoicelists[i]['newPrice']).toString())),
                    ],
                  ),
              ],
            ),

            pw.SizedBox(height: 30),
            // for (int i = 0; i < invoicelists.length; i++)
            pw.Row(
                children: [
                  pw.Text("Total Product Quantity :",style:  pw.TextStyle(fontWeight: pw.FontWeight.bold,fontSize: 17)),
                  pw.Text(totalProducts,style:  pw.TextStyle(fontSize: 17)),
                ]
            ),
            pw.Row(
                children: [
                  pw.Text("Total Price :",style:  pw.TextStyle(fontWeight: pw.FontWeight.bold,fontSize: 17)),
                  pw.Text(totalPrice2,style:  pw.TextStyle(fontSize: 17)),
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
      filename: 'invoice_report$DateTime.pdf',
    );
  }

  // ========== Stream Setup ========== //

  void _setupOrdersStream() {
    isLoading(true);

    _ordersSubscription = _firestore
        .collection("shop_orders")
        .where("user_id", isEqualTo: userId)
        .orderBy("created_at", descending: true)
        .snapshots()
        .listen((querySnapshot) {
      orders.assignAll(OrdersModel.fromJsonList(querySnapshot.docs));
      isLoading(false);
    }, onError: (error) {
      Get.snackbar("Error", "Failed to stream orders: ${error.toString()}");
      isLoading(false);
    });
  }

  // ========== Order CRUD Operations ========== //

  /// Creates a new order in Firestore
  Future<void> createOrder({required Map<String, dynamic> data}) async {
    try {
      isLoading(true);
      await _firestore.collection("shop_orders").add(data);
      // No need to manually refresh as stream will update automatically
    } catch (e) {
      Get.snackbar("Error", "Failed to create order: ${e.toString()}");
      rethrow;
    } finally {
      isLoading(false);
    }
  }



  /// Updates an order's status
  Future<void> updateOrderStatus({
    required String orderId,
    required String newStatus,
  }) async {
    try {
      isLoading(true);
      await _firestore
          .collection("shop_orders")
          .doc(orderId)
          .update({'status': newStatus});

      Get.snackbar("Success", "Order status updated");
    } catch (e) {
      Get.snackbar("Error", "Failed to update status: ${e.toString()}");
    } finally {
      isLoading(false);
    }
  }

  // ========== Helpers ========== //

  /// Calculates total quantity of products in an order
  int calculateTotalQuantity(List<OrderProductModel> products) {
    return products.fold(0, (sum, product) => sum + product.quantity);
  }

  /// Filtered orders based on status
  List<OrdersModel> get filteredOrders {
    if (statusFilter.value == "all") {
      return orders;
    }
    return orders.where((order) => order.status == statusFilter.value).toList();
  }


}

