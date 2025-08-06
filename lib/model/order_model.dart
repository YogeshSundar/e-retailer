import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// MODELS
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

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'image': image,
    'quantity': quantity,
    'single_price': singlePrice,
    'total_price': totalPrice,
  };
}

class OrdersModel {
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
  final List<OrderProductModel> products;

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
    required this.products,
  });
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
      products: products ?? this.products,
    );
  }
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
        .map((e) => OrdersModel.fromJson(e.data() as Map<String, dynamic>, e.id))
        .toList();
  }

  Map<String, dynamic> toJson() => {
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
