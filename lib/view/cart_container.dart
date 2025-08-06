import 'package:flutter/material.dart';

class CartContainer extends StatelessWidget {
  final String image;
  final String name;
  final double new_price;
  final double old_price;
  final int maxQuantity;
  final int selectedQuantity;
  final String productId;
  final Function(int) onQuantityChanged;

  const CartContainer({
    super.key,
    required this.image,
    required this.name,
    required this.new_price,
    required this.old_price,
    required this.maxQuantity,
    required this.selectedQuantity,
    required this.productId,
    required this.onQuantityChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            Image.network(image, width: 80, height: 80, fit: BoxFit.cover),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text("₹$new_price",
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  if (old_price > 0)
                    Text("₹$old_price",
                        style: const TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: Colors.grey,
                        )),
                ],
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: selectedQuantity > 0
                      ? () => onQuantityChanged(selectedQuantity - 1)
                      : null,
                ),
                Text(selectedQuantity.toString()),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: selectedQuantity < maxQuantity
                      ? () => onQuantityChanged(selectedQuantity + 1)
                      : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}