import 'dart:ffi';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class CartModel {
  final String productId;
  final int quantity;
  // final DateTime addedAt;

  CartModel({
    required this.productId,
    required int quantity,
    // DateTime? addedAt,
  })  : quantity = quantity;
        // addedAt = addedAt ?? DateTime.now();

  // Convert to JSON for Firestore
  Map<String, dynamic> toJson() => {
    'product_id': productId,
    'quantity': quantity,
    // 'added_at': addedAt.toIso8601String(),
  };

  // Create from JSON
  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      productId: json['product_id']?.toString() ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      // addedAt: json['added_at'] != null
      //     ? DateTime.parse(json['added_at'].toString())
      //     : DateTime.now(),
    );
  }

  // For creating a copy with updated values
  CartModel copyWith({
    String? productId,
    int? quantity,
    // DateTime? addedAt,
  }) {
    return CartModel(
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      // addedAt: addedAt ?? this.addedAt,
    );
  }

  // Convert list of Firestore documents
  static List<CartModel> fromFirestoreList(List<QueryDocumentSnapshot> list) {
    return list.map((doc) {
      return CartModel.fromJson(doc.data() as Map<String, dynamic>)
          .copyWith(); // Can add additional processing here
    }).toList();
  }

  // Helper method to create empty cart item
  static CartModel empty() => CartModel(
    productId: '',
    quantity: 0,
  );

  // Equality check
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is CartModel &&
              runtimeType == other.runtimeType &&
              productId == other.productId;

  @override
  int get hashCode => productId.hashCode;

  // For debugging
  @override
  String toString() {
    return 'CartModel{product_id: $productId, quantity: ${quantity}}';
  }
}