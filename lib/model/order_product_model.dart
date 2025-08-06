import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class OrderProductModel {
  final String id;
  final String name;
  final String image;
  final int quantity;
  final int singlePrice;
  final int totalPrice;

  OrderProductModel({
    required this.id,
    required this.name,
    required this.image,
    required this.quantity,
    required this.singlePrice,
    required this.totalPrice,
  });

  factory OrderProductModel.fromJson(Map<String, dynamic> json) {
    return OrderProductModel(
      id: json["id"] ?? "",
      name: json["name"] ?? "",
      image: json["image"] ?? "",
      quantity: json["quantity"] ?? 0,
      singlePrice: json["single_price"] ?? 0,
      totalPrice: json["total_price"] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'quantity': quantity,
      'single_price': singlePrice,
      'total_price': totalPrice,
    };
  }
}

class OrdersModel extends GetxController {
  final String id;
  final String email;
  final String name;
  final String phone;
  final String status;
  final String userId;
  final String address;
  final int discount;
  final int total;
  final int createdAt;
  final RxList<OrderProductModel> products;

  OrdersModel({
    required this.id,
    required this.createdAt,
    required this.email,
    required this.name,
    required this.phone,
    required this.address,
    required this.status,
    required this.userId,
    required this.discount,
    required this.total,
    required List<OrderProductModel> products,
  }) : products = products.obs;

  // Reactive status for real-time updates
  RxString get rxStatus => status.obs;

  // Total getter with reactive updates
  RxInt get rxTotal => total.obs;

  factory OrdersModel.fromJson(Map<String, dynamic> json, String id) {
    return OrdersModel(
      id: id,
      createdAt: json["created_at"] ?? 0,
      email: json["email"] ?? "",
      name: json["name"] ?? "",
      phone: json["phone"] ?? "",
      status: json["status"] ?? "",
      address: json["address"] ?? "",
      userId: json["user_id"] ?? "",
      discount: json["discount"] ?? 0,
      total: json["total"] ?? 0,
      products: (json["products"] as List<dynamic>?)
          ?.map((e) => OrderProductModel.fromJson(e))
          .toList() ??
          [],
    );
  }

  static List<OrdersModel> fromJsonList(List<QueryDocumentSnapshot> list) {
    return list
        .map((e) => OrdersModel.fromJson(
      e.data() as Map<String, dynamic>,
      e.id,
    ))
        .toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'created_at': createdAt,
      'email': email,
      'name': name,
      'phone': phone,
      'status': status,
      'address': address,
      'user_id': userId,
      'discount': discount,
      'total': total,
      'products': products.map((product) => product.toJson()).toList(),
    };
  }

  // Reactive copyWith method
  OrdersModel copyWith({
    String? id,
    int? createdAt,
    String? email,
    String? name,
    String? phone,
    String? address,
    String? status,
    String? userId,
    int? discount,
    int? total,
    List<OrderProductModel>? products,
  }) {
    return OrdersModel(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      email: email ?? this.email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      status: status ?? this.status,
      userId: userId ?? this.userId,
      discount: discount ?? this.discount,
      total: total ?? this.total,
      products: products ?? this.products.toList(),
    );
  }

  // Update status method
  Future<void> updateStatus(String newStatus) async {
    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(id)
          .update({'status': newStatus});
     final status = newStatus;
      rxStatus.value = newStatus;
      update(); // Notify listeners
    } catch (e) {
      Get.snackbar('Error', 'Failed to update order status');
      rethrow;
    }
  }

  // Add product to order
  void addProduct(OrderProductModel product) {
    products.add(product);
    _recalculateTotal();
    update();
  }

  // Remove product from order
  void removeProduct(String productId) {
    products.removeWhere((p) => p.id == productId);
    _recalculateTotal();
    update();
  }

  // Recalculate total when products change
  void _recalculateTotal() {
   final total = products.fold(0, (sum, product) => sum! + product.totalPrice);
    rxTotal.value = total;
  }

  // Stream for real-time order updates
  Stream<OrdersModel> streamOrder() {
    return FirebaseFirestore.instance
        .collection('orders')
        .doc(id)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists) {
        return OrdersModel.fromJson(snapshot.data()!, snapshot.id);
      }
      return this;
    });
  }
}