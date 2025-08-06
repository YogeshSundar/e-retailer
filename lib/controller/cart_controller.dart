import 'dart:async';

import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/cart_model.dart';
import '../model/product_model.dart';

class CartController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final User? user = FirebaseAuth.instance.currentUser;

  // Reactive state
  var isLoading = true.obs;
  var cartItems = <CartModel>[].obs;
  var products = <ProductsModel>[].obs;
  var totalCost = 0.obs; // Changed to int to match your ProductsModel
  var totalItems = 0.obs;

  StreamSubscription<QuerySnapshot>? _cartStream;

  @override
  void onInit() {
    if (user != null) {
      _initCartStream();
      _fetchProducts();
    }
    super.onInit();
  }

  @override
  void onClose() {
    _cartStream?.cancel();
    super.onClose();
  }

  void _initCartStream() {
    print(user?.uid);
    _firestore
        .collection('shop_retailer')
        .doc(user?.uid)
        .collection('cart')
        // .orderBy('added_at', descending: true)
        .snapshots()
        .listen((snapshot) async {
      try {
        isLoading(true);
        cartItems.value = CartModel.fromFirestoreList(snapshot.docs);
        totalItems.value = _calculateTotalItems();
        await _fetchProducts();
        calculateTotal();
      } catch (e) {
        Get.snackbar('Error', 'Failed to update cart: ${e.toString()}');
      } finally {
        isLoading(false);
      }
    }, onError: (error) {
      isLoading(false);
      Get.snackbar('Error', 'Cart stream error: ${error.toString()}');
    });
  }

  Future<void> _fetchProducts() async {
    if (cartItems.isEmpty) {
      products.clear();
      return;
    }

    try {
      final productIds = cartItems.map((item) => item.productId).toList();
      // Split into chunks of 10 to handle Firestore limitations
      final chunks = [];
      for (var i = 0; i < productIds.length; i += 10) {
        chunks.add(productIds.sublist(i, i + 10 > productIds.length ? productIds.length : i + 10));
      }

      List<ProductsModel> allProducts = [];
      for (final chunk in chunks) {
        final snapshot = await _firestore
            .collection('shop_products')
            // .where("role",isEqualTo: "user")
            .where(FieldPath.documentId, whereIn: chunk)
            .get();

        allProducts.addAll(ProductsModel.fromJsonList(snapshot.docs));
      }

      products.value = allProducts;
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch products: ${e.toString()}');
    }
  }

  int _calculateTotalItems() {
    return cartItems.fold(0, (total, item) => total + item.quantity);
  }

  void calculateTotal() {
    int total = 0;
    for (final item in cartItems) {
      final product = products.firstWhereOrNull((p) => p.id == item.productId);
      if (product != null) {
        total += (product.newPrice! * item.quantity)!;
      }
    }
    totalCost.value = total;
  }

  Future<void> addToCart(String productId) async {
    try {
      if (user == null) throw Exception("User not authenticated");

      final docRef = _firestore
          .collection('shop_retailer')
          .doc(user!.uid)
          .collection('cart')
          .doc(productId);

      await _firestore.runTransaction((transaction) async {
        final doc = await transaction.get(docRef);
        if (doc.exists) {
          final currentQuantity = (doc.data()?['quantity'] as num).toInt();
          final product = await _firestore.collection('shop_products').doc(productId).get();
          final maxQty = (product.data()?['quantity'] as num).toInt();

          if (currentQuantity >= maxQty) {
            throw Exception("Maximum quantity reached");
          }

          transaction.update(docRef, {
            'quantity': FieldValue.increment(1),
            // 'added_at': FieldValue.serverTimestamp(),
          });
        } else {
          transaction.set(docRef, {
            'product_id': productId,
            'quantity': 1,
            // 'added_at': FieldValue.serverTimestamp(),
          });
        }
      });
    } catch (e) {
      Get.snackbar('Error', e.toString());
      rethrow;
    }
  }

  Future<void> removeFromCart(String productId) async {
    try {
      await _firestore
          .collection('shop_retailer')
          .doc(user?.uid)
          .collection('cart')
          .doc(productId)
          .delete();
    } catch (e) {
      Get.snackbar('Error', 'Failed to remove item: ${e.toString()}');
      rethrow;
    }
  }

  Future<void> updateQuantity(String productId, int newQuantity) async {
    try {
      if (newQuantity < 1) {
        await removeFromCart(productId);
        return;
      }

      // Check against max quantity
      final product = await _firestore.collection('shop_products').doc(productId).get();
      final maxQty = (product.data()?['quantity'] as num).toInt();

      if (newQuantity > maxQty) {
        throw Exception("Cannot exceed maximum quantity of $maxQty");
      }

      await _firestore
          .collection('shop_retailer')
          .doc(user?.uid)
          .collection('cart')
          .doc(productId)
          .update({
        'quantity': newQuantity,
        // 'added_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      Get.snackbar('Error', e.toString());
      rethrow;
    }
  }

  Future<void> incrementQuantity(String productId) async {
    try {
      final doc = await _firestore
          .collection('shop_retailer')
          .doc(user?.uid)
          .collection('cart')
          .doc(productId)
          .get();

      if (!doc.exists) return;

      final currentQty = (doc.data()?['quantity'] as num).toInt();
      final product = await _firestore.collection('shop_products').doc(productId).get();
      final maxQty = (product.data()?['quantity'] as num).toInt();

      if (currentQty >= maxQty) {
        throw Exception("Maximum quantity reached");
      }

      await doc.reference.update({
        'quantity': FieldValue.increment(1),
        // 'added_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      Get.snackbar('Error', e.toString());
      rethrow;
    }
  }

  Future<void> decrementQuantity(String productId) async {
    try {
      final item = cartItems.firstWhere((item) => item.productId == productId);
      if (item.quantity > 1) {
        await _firestore
            .collection('shop_retailer')
            .doc(user?.uid)
            .collection('cart')
            .doc(productId)
            .update({
          'quantity': FieldValue.increment(-1),
          // 'added_at': FieldValue.serverTimestamp(),
        });
      } else {
        await removeFromCart(productId);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to decrease quantity: ${e.toString()}');
      rethrow;
    }
  }

  Future<void> emptyCart() async {
    try {
      final batch = _firestore.batch();
      final snapshot = await _firestore
          .collection('shop_retailer')
          .doc(user?.uid)
          .collection('cart')
          .get();

      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    } catch (e) {
      Get.snackbar('Error', 'Failed to empty cart: ${e.toString()}');
      rethrow;
    }
  }

  ProductsModel? getProduct(String productId) {
    return products.firstWhereOrNull((product) => product.id == productId);
  }

  CartModel? getCartItem(String productId) {
    return cartItems.firstWhereOrNull((item) => item.productId == productId);
  }

  bool isInCart(String productId) {
    return cartItems.any((item) => item.productId == productId);
  }

  int getCartQuantity(String productId) {
    final item = cartItems.firstWhereOrNull((item) => item.productId == productId);
    return item?.quantity ?? 0;
  }
}