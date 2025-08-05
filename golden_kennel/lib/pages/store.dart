// lib/pages/store_page.dart

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:golden_kennel/models/store_model.dart';
import 'package:golden_kennel/pages/cart_page.dart';
import 'package:golden_kennel/pages/notification.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'product_details_page.dart';

class StorePage extends StatefulWidget {
  const StorePage({Key? key}) : super(key: key);

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  List<StoreModel> _products = [];
  String _searchQuery = '';
  bool _isLoading = true;
  String? _error;

  int _cartCount = 0;
  int _unreadCount = 0; // ← Unread notifications badge

  @override
  void initState() {
    super.initState();
    _fetchProducts();
    _fetchCartCount();
    _fetchUnreadNotificationsCount();
  }

  /// Fetch all products from backend
  Future<void> _fetchProducts() async {
    try {
      final resp = await http.get(Uri.parse('http://localhost:3000/products'));
      if (resp.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(resp.body);
        final List<dynamic> data = jsonData['products'] ?? [];
        setState(() {
          _products = data.map((e) => StoreModel.fromJson(e)).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Failed to load products: ${resp.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error fetching products: $e';
        _isLoading = false;
      });
    }
  }

  /// Fetch the current cart items for this pet and update _cartCount
  Future<void> _fetchCartCount() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      setState(() => _cartCount = 0);
      return;
    }

    final url = Uri.parse('http://localhost:3000/my_cart');
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };

    try {
      final response = await http.get(url, headers: headers);
      if (response.statusCode == 200) {
        final resBody = json.decode(response.body);
        if (resBody['success'] == true && resBody['cartItems'] is List) {
          setState(() {
            _cartCount = (resBody['cartItems'] as List).length;
          });
        } else {
          setState(() => _cartCount = 0);
        }
      } else {
        setState(() => _cartCount = 0);
      }
    } catch (e) {
      setState(() => _cartCount = 0);
    }
  }

  /// Fetch and count unchecked notifications for the current pet
  Future<void> _fetchUnreadNotificationsCount() async {
    final prefs = await SharedPreferences.getInstance();
    final petId = prefs.getInt('petId');
    final token = prefs.getString('token') ?? '';
    if (petId == null) {
      setState(() => _unreadCount = 0);
      return;
    }

    final url = Uri.parse('http://localhost:3000/pets/$petId/notifications');
    final resp = await http.get(url, headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    });

    if (resp.statusCode == 200) {
      final body = json.decode(resp.body);
      final List<dynamic> notes = body['notifications'] ?? [];
      final count = notes.where((n) => n['checked'] == 0).length;
      setState(() => _unreadCount = count);
    } else {
      setState(() => _unreadCount = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _products
        .where((p) => p.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Text(
            _error!,
            style: const TextStyle(color: Colors.red),
          ),
        ),
      );
    }

    final promos = filtered.take(3).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.purple,
        title: TextField(
          decoration: const InputDecoration(
            hintText: 'Search products',
            hintStyle: TextStyle(color: Colors.white70),
            border: InputBorder.none,
            icon: Icon(Icons.search, color: Colors.white),
          ),
          style: const TextStyle(color: Colors.white),
          onChanged: (val) => setState(() => _searchQuery = val),
        ),
        centerTitle: true,
        actions: [
          // 🔔 Notifications icon with badge
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NotificationsPage()),
                ).then((_) {
                  _fetchUnreadNotificationsCount();
                });
              },
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(Icons.notifications, size: 28, color: Colors.white),
                  if (_unreadCount > 0)
                    Positioned(
                      top: 4,
                      right: 0,
                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints:
                            const BoxConstraints(minWidth: 16, minHeight: 16),
                        child: Text(
                          '$_unreadCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // 🛒 Cart icon with badge
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartPage()),
                ).then((_) {
                  _fetchCartCount();
                });
              },
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(Icons.shopping_cart, size: 28, color: Colors.white),
                  if (_cartCount > 0)
                    Positioned(
                      top: 6,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints:
                            const BoxConstraints(minWidth: 20, minHeight: 20),
                        child: Text(
                          '$_cartCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            const SizedBox(height: 10),

            // Top Carousel
            CarouselSlider(
              options: CarouselOptions(
                height: 180,
                autoPlay: true,
                enlargeCenterPage: true,
                viewportFraction: 0.9,
                autoPlayInterval: const Duration(seconds: 3),
              ),
              items: promos.map((product) {
                return Builder(builder: (context) {
                  return Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: product.image != null
                            ? Image.network(
                                product.image!,
                                fit: BoxFit.cover,
                                width: double.infinity,
                              )
                            : Container(color: Colors.white),
                      ),
                      Positioned(
                        bottom: 12,
                        right: 12,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ProductDetailsPage(product: product),
                              ),
                            ).then((_) {
                              _fetchCartCount();
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: const Text('Shop Now'),
                        ),
                      ),
                    ],
                  );
                });
              }).toList(),
            ),

            const SizedBox(height: 10),

            // Grid of all filtered products
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.65,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemBuilder: (context, i) => _ProductCard(
                product: filtered[i],
                onCardTapped: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ProductDetailsPage(product: filtered[i]),
                    ),
                  ).then((_) {
                    _fetchCartCount();
                  });
                },
                onAddToCart: () async {
                  await _showAddToCartSnack(context);
                  _fetchCartCount();
                },
              ),
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddToCartSnack(BuildContext context) async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('To add an item, please open its details.'),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final StoreModel product;
  final VoidCallback onCardTapped;
  final VoidCallback onAddToCart;

  const _ProductCard({
    Key? key,
    required this.product,
    required this.onCardTapped,
    required this.onAddToCart,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final hasDiscount = product.discount > 0;
    final discountedPrice =
        product.price * (1 - product.discount / 100);

    return GestureDetector(
      onTap: onCardTapped,
      child: Card(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
        elevation: 3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12)),
                child: product.image != null
                    ? Image.network(product.image!,
                        fit: BoxFit.cover,
                        width: double.infinity)
                    : Container(color: Colors.grey[300]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: hasDiscount
                  ? Row(
                      children: [
                        Text(
                          'Rs.${discountedPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Rs.${product.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.grey,
                            decoration:
                                TextDecoration.lineThrough,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius:
                                BorderRadius.circular(4),
                          ),
                          child: Text(
                            '-${product.discount}%',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight:
                                    FontWeight.bold),
                          ),
                        ),
                      ],
                    )
                  : Text(
                      'Rs.${product.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold),
                    ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
