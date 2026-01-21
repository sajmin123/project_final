import 'package:flutter/material.dart';
import '../models/product.dart';

class CartItem {
  final Product product;
  int quantity;
  CartItem({required this.product, required this.quantity});
  double get total => product.price * quantity;
}

class CartScreen extends StatefulWidget {
  final Map<String, CartItem> items;
  const CartScreen({super.key, required this.items});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  double get total {
    double t = 0;
    for (final e in widget.items.values) {
      t += e.total;
    }
    return t;
  }

  void _remove(String id) {
    setState(() {
      widget.items.remove(id);
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Removed from cart')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: ListView.separated(
                itemCount: widget.items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = widget.items.values.elementAt(index);
                  return Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(item.product.imageUrl, width: 56, height: 56, fit: BoxFit.cover),
                      ),
                      title: Text(item.product.title),
                      subtitle: Text('Qty: ${item.quantity} • \$${item.product.price.toStringAsFixed(2)}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () {
                              setState(() {
                                if (item.quantity > 1) {
                                  item.quantity -= 1;
                                } else {
                                  widget.items.remove(item.product.id);
                                }
                              });
                            },
                            icon: Icon(Icons.remove_circle_outline, color: theme.colorScheme.primary),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                item.quantity += 1;
                              });
                            },
                            icon: Icon(Icons.add_circle_outline, color: theme.colorScheme.primary),
                          ),
                          IconButton(
                            onPressed: () => _remove(item.product.id),
                            icon: const Icon(Icons.delete, color: Colors.redAccent),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
              ),
              child: Row(
                children: [
                  Expanded(child: Text('Total: \$${total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600))),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                    ),
                    onPressed: () {},
                    child: const Text('Checkout'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
