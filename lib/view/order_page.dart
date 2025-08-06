import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/order_controller.dart';
import '../model/order_model.dart';

class ViewOrderPage extends StatefulWidget {

  ViewOrderPage({super.key});

  @override
  State<ViewOrderPage> createState() => _ViewOrderPageState();
}

class _ViewOrderPageState extends State<ViewOrderPage> {
  // final OrderController _controller = Get.find<OrderController>();
  final OrderController _controller = Get.put(OrderController());

  final OrdersModel? order = Get.arguments as OrdersModel?;

  final TextEditingController _searchController = TextEditingController();

  RxList<OrdersModel> filteredOrders = <OrdersModel>[].obs;

  @override
  Widget build(BuildContext context) {
    // Initializing the filteredOrders list when the page is built
    filteredOrders.value = _controller.orders;

    // Search bar functionality
    _searchController.addListener(() {
      String query = _searchController.text.toLowerCase();
      if (query.isEmpty) {
        filteredOrders.value = _controller.orders;
      } else {
        filteredOrders.value = _controller.orders.where((order) {
          // return order.name.toLowerCase().contains(query);
          return order.products.any((product) =>
                product.name.toLowerCase().contains(query.toLowerCase()));
          }).toList();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Summary'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search Orders...',
                prefixIcon: const Icon(Icons.search),
                filled: true,  // This enables the background color
                fillColor: Colors.white,  // Set the background color here
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

          ),
        ),
      ),
      body: Obx(() {
        if (_controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (_controller.orders == null || filteredOrders.isEmpty) {
          return const Center(child: Text('No orders found.'));
        }

        return ListView.builder(
          itemCount: filteredOrders.length,
          itemBuilder: (context, index) {
            final order = filteredOrders[index];
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildOrderHeader(order),
                          const SizedBox(height: 16),
                          _buildDeliveryCard(order),
                          const SizedBox(height: 16),
                          _buildProductsList(order),
                          const SizedBox(height: 16),
                          _buildOrderSummaryCard(order),
                          if (order.status == "IN_ORDER" || order.status == "ON_THE_WAY")
                            _buildActionButtons(order),
                          SizedBox(height: 30),
                          Container(
                            height: 5, // thickness
                            margin: EdgeInsets.only(left: 10, right: 10), // indent and endIndent
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(10), // adjust for roundness
                            ),
                          ),
                          SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 30)
                ],
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildOrderHeader(OrdersModel order) {
    return Row(
      children: [
        // Expanded(
        //   child: Text(
        //     maxLines: 2,
        //     'OrderId : ${order.id}',
        //     style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        //   ),
        // ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _getStatusColor(order.status),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            _getStatusText(order.status),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryCard(OrdersModel order) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Delivery Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(height: 24),
            _buildDetailRow('Order Id', order.id),
            _buildDetailRow('Order Date', _formatDate(order.createdAt)),
            _buildDetailRow('Customer', order.name),
            _buildDetailRow('Contact', order.phone),
            _buildDetailRow('Delivery Address', order.address),
          ],
        ),
      ),
    );
  }

  Widget _buildProductsList(OrdersModel order) {
    if (order.products.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            children: [
              Icon(Icons.shopping_cart_outlined, size: 48, color: Colors.grey),
              SizedBox(height: 16),
              Text('No products in this order'),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Order Items', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(height: 24),
            ...order.products.map((product) => _buildProductItem(product)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildProductItem(OrderProductModel product) {
    return Obx(() {
      final isHovered = _controller.hoveredProductId.value == product.id;
      return AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isHovered ? Colors.blue.shade50 : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: InkWell(
          onHover: (hovering) => _controller.hoveredProductId.value = hovering ? product.id : '',
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    product.image,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                      const SizedBox(height: 4),
                      Text('${product.quantity} × ₹${product.singlePrice}', style: TextStyle(color: Colors.grey.shade600)),
                    ],
                  ),
                ),
                Text('₹${product.totalPrice}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildOrderSummaryCard(OrdersModel order) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Order Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(height: 24),
            _buildSummaryRow('Subtotal', '₹${order.total + order.discount}'),
            _buildSummaryRow('Discount', '-₹${order.discount}'),
            const Divider(height: 24),
            _buildSummaryRow('Total Amount', '₹${order.total}', isTotal: true),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(OrdersModel order) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () => _showModifyOptions(order),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('MODIFY ORDER'),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
          Expanded(child: Text(value, style: TextStyle(color: Colors.grey.shade700))),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(label, style: TextStyle(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            fontSize: isTotal ? 16 : 14,
          )),
          const Spacer(),
          Text(value, style: TextStyle(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            fontSize: isTotal ? 18 : 14,
            color: isTotal ? Colors.blue : Colors.black,
          )),
        ],
      ),
    );
  }

  void _showModifyOptions(OrdersModel order) {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Order Options', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.cancel, color: Colors.red),
              title: const Text('Cancel Order'),
              onTap: () {
                Get.back();
                _confirmCancelOrder(order);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.arrow_back),
              title: const Text('Go Back'),
              onTap: () => Get.back(),
            ),
          ],
        ),
      ),
    );
  }

  // void _confirmCancelOrder(OrdersModel order) {
  void _confirmCancelOrder(OrdersModel order) {
    // Store context before any async operations
    final currentContext = context;

    showDialog(
      context: currentContext,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Cancellation'),
        content: const Text('Are you sure you want to cancel this order? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('NO', style: TextStyle(color: Colors.blue)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop(); // Close dialog immediately

              try {
                await _controller.updateOrderStatus(orderId: order.id, newStatus: 'CANCELLED');

                // Use Get.snackbar instead of ScaffoldMessenger to avoid context issues
                Get.snackbar(
                  'Order Cancelled',
                  'Your order has been successfully cancelled\nAnother queries please contact help center',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
              } catch (e) {
                Get.snackbar(
                  'Error',
                  'Failed to cancel order: ${e.toString()}',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
              }
            },
            child: const Text('YES, CANCEL', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'IN_ORDER': return Colors.blue;
      case 'ON_THE_WAY': return Colors.orange;
      case 'DELIVERED': return Colors.green;
      case 'CANCELLED': return Colors.red;
      default: return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'IN_ORDER': return 'Processing';
      case 'ON_THE_WAY': return 'Shipped';
      case 'DELIVERED': return 'Delivered';
      case 'CANCELLED': return 'Cancelled';
      default: return status;
    }
  }

  String _formatDate(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return '${date.day}/${date.month}/${date.year} at ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
