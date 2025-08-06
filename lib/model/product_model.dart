import 'package:cloud_firestore/cloud_firestore.dart';

class ProductsModel {
  final String? id;
  final String? name;
  final String? description;
  final String? image;
  final int? oldPrice;
  final int? newPrice;
  final String? category;
  final int? maxQuantity;

  ProductsModel({
     this.id,
     this.name,
     this.description,
     this.image,
     this.oldPrice,
     this.newPrice,
     this.category,
     this.maxQuantity,
  });

  factory ProductsModel.fromJson(Map<String, dynamic> json, String id) {
    return ProductsModel(
      id: id,
      name: json["name"]?.toString() ?? "",
      description: json["desc"]?.toString() ?? "No description available",
      image: json["image"]?.toString() ?? "",
      oldPrice: (json["old_price"] as num?)?.toInt() ?? 0,
      newPrice: (json["new_price"] as num?)?.toInt() ?? 0,
      category: json["category"]?.toString() ?? "",
      maxQuantity: (json["quantity"] as num?)?.toInt() ?? 0,
    );
  }

  static List<ProductsModel> fromJsonList(List<QueryDocumentSnapshot> list) {
    return list.map((doc) => ProductsModel.fromJson(
      doc.data() as Map<String, dynamic>,
      doc.id,
    )).toList();
  }

  // Add toJson if needed for writing back to Firestore
  Map<String, dynamic> toJson() => {
    "name": name,
    "desc": description,
    "image": image,
    "old_price": oldPrice,
    "new_price": newPrice,
    "category": category,
    "quantity": maxQuantity,
  };
}