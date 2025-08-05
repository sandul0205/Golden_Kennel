import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/store_model.dart';
import 'add_edit_product_page.dart';

class StoreItemsPage extends StatefulWidget {
  const StoreItemsPage({Key? key}) : super(key: key);
  @override
  _StoreItemsPageState createState() => _StoreItemsPageState();
}

class _StoreItemsPageState extends State<StoreItemsPage> {
  List<StoreModel> _products = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() => _loading = true);
    final res = await http.get(Uri.parse('http://localhost:3000/admin/products'));
    if (res.statusCode == 200) {
      final data = json.decode(res.body) as Map<String, dynamic>;
      setState(() {
        _products = (data['products'] as List)
            .map((e) => StoreModel.fromJson(e as Map<String, dynamic>))
            .toList();
      });
    }
    setState(() => _loading = false);
  }

  Future<void> _deleteProduct(int id) async {
    final res = await http.delete(Uri.parse('http://localhost:3000/admin/products/$id'));
    if (res.statusCode == 200) {
      _loadProducts();
    } else {
      String msg;
      try {
        msg = (json.decode(res.body) as Map<String, dynamic>)['message']
            as String? ?? 'Failed to delete product.';
      } catch (_) {
        msg = 'Failed to delete product (status ${res.statusCode}).';
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Store Items (Admin)')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _products.isEmpty
              ? const Center(child: Text('No products yet.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _products.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (_, i) {
                    final p = _products[i];
                    return Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      elevation: 3,
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: SizedBox(
                          width: 60,
                          height: 60,
                          child: (p.image != null && p.image!.isNotEmpty)
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: Image.network(
                                    p.image!,
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        const Icon(Icons.broken_image),
                                  ),
                                )
                              : const Icon(Icons.store,
                                  size: 48, color: Colors.grey),
                        ),
                        title: Text(p.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          '\$${p.price.toStringAsFixed(2)} • ${p.petType}\n'
                          'Stock: ${p.qty}',    // ← show qty here
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit,
                                  color: Colors.orange),
                              onPressed: () async {
                                final updated = await Navigator.of(context)
                                    .push<bool>(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        AddEditProductPage(product: p),
                                  ),
                                );
                                if (updated == true) _loadProducts();
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  color: Colors.red),
                              onPressed: () => _deleteProduct(p.productId),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          final created = await Navigator.of(context)
              .push<bool>(MaterialPageRoute(
            builder: (_) => const AddEditProductPage(),
          ));
          if (created == true) _loadProducts();
        },
      ),
    );
  }
}
