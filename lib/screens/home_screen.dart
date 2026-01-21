import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/auth_service.dart';
import '../services/product_service.dart';
import '../widgets/product_card.dart';
import '../widgets/cart_button.dart';
import 'add_edit_product_screen.dart';
import 'cart_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ProductService _service = ProductService();
  final TextEditingController _searchController = TextEditingController();
  List<Product> _products = [];
  bool _loading = true;
  Map<String, CartItem> _cart = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load({String? search}) async {
    setState(() {
      _loading = true;
    });
    try {
      final items = await _service.getProducts(search: search);
      setState(() {
        _products = items;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Load error: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  void _addToCart(Product p) {
    setState(() {
      final existing = _cart[p.id];
      if (existing == null) {
        _cart[p.id] = CartItem(product: p, quantity: 1);
      } else {
        existing.quantity += 1;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to cart')));
  }

  Future<void> _delete(Product p) async {
    try {
      await _service.deleteProduct(p.id);
      await _load(search: _searchController.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Deleted')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Delete error: $e')));
    }
  }

  Future<void> _logout() async {
    await AuthService().logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const HomeScreen()), (route) => false);
  }

  Future<void> _openAdd() async {
    final changed = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => const AddEditProductScreen()));
    if (changed == true) {
      await _load(search: _searchController.text.trim());
    }
  }

  Future<void> _openEdit(Product p) async {
    final changed = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => AddEditProductScreen(product: p)));
    if (changed == true) {
      await _load(search: _searchController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Coffee Shop'),
        actions: [
          CartButton(
            count: _cart.values.fold<int>(0, (sum, e) => sum + e.quantity),
            onTap: () async {
              await Navigator.of(context).push(MaterialPageRoute(builder: (_) => CartScreen(items: _cart)));
              setState(() {});
            },
          ),
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAdd,
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
              ),
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: 'Search coffee',
                  prefixIcon: Icon(Icons.search),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                ),
                onChanged: (v) => _load(search: v.trim()),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: () => _load(search: _searchController.text.trim()),
                      child: GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                        itemCount: _products.length,
                        itemBuilder: (context, index) {
                          final p = _products[index];
                          return ProductCard(
                            product: p,
                            onAddToCart: () => _addToCart(p),
                            onEdit: () => _openEdit(p),
                            onDelete: () => _delete(p),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
