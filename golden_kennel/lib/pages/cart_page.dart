// lib/pages/cart_page.dart

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CartItem {
  final int cartItemId;
  final int productId;
  final int quantity;
  final String productName;
  final double productPrice;
  final int productDiscount;
  final String? productImage;

  CartItem({
    required this.cartItemId,
    required this.productId,
    required this.quantity,
    required this.productName,
    required this.productPrice,
    required this.productDiscount,
    this.productImage,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      cartItemId: json['cart_item_id'],
      productId: json['product_id'],
      quantity: json['quantity'],
      productName: json['product_name'],
      productPrice: (json['product_price'] as num).toDouble(),
      productDiscount: json['product_discount'],
      productImage: json['product_image'],
    );
  }
}

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<CartItem> _cartItems = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchCartItems();
  }

  Future<void> _fetchCartItems() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) {
      setState(() {
        _errorMessage = 'You must be logged in to view your cart.';
        _isLoading = false;
      });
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
        final Map<String, dynamic> resBody = json.decode(response.body);
        if (resBody['success'] == true && resBody['cartItems'] is List) {
          final List<dynamic> rawList = resBody['cartItems'];
          setState(() {
            _cartItems = rawList
                .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
                .toList();
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = 'Failed to load cart items.';
            _isLoading = false;
          });
        }
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        setState(() {
          _errorMessage = 'Authentication failed. Please log in again.';
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Server error: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error fetching cart: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _removeFromCart(int productId) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) {
      setState(() {
        _errorMessage = 'You must be logged in to remove items from cart.';
        _isLoading = false;
      });
      return;
    }

    final url = Uri.parse('http://localhost:3000/remove_from_cart');
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
    final body = json.encode({'productId': productId});

    try {
      final response = await http.post(url, headers: headers, body: body);
      if (response.statusCode == 200) {
        final resBody = json.decode(response.body);
        if (resBody['success'] == true) {
          await _fetchCartItems();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(resBody['message'] ?? 'Item removed from cart')),
          );
        } else {
          setState(() {
            _errorMessage = resBody['message'] ?? 'Failed to remove item.';
            _isLoading = false;
          });
        }
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        setState(() {
          _errorMessage = 'Authentication failed. Please log in again.';
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Server error: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error removing from cart: $e';
        _isLoading = false;
      });
    }
  }

  double get _cartTotal {
    return _cartItems.fold(0.0, (sum, item) {
      final priceAfterDiscount =
          item.productPrice * (1 - item.productDiscount / 100);
      return sum + priceAfterDiscount * item.quantity;
    });
  }

  /// Opens a two‐step dialog:
  ///   Step 1: Show an Order Summary (item name, quantity, unit price, line total)
  ///   Step 2: Buttons “Cancel” (close dialog) and “Confirm Purchase” (call /checkout)
  Future<void> _showOrderSummaryAndCheckout(BuildContext context) async {
    bool confirming = false;

    await showDialog(
      context: context,
      barrierDismissible: false, // force user to pick an action
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            final hasItems = _cartItems.isNotEmpty;
            if (!hasItems) {
              return AlertDialog(
                title: const Text('No items in cart'),
                content: const Text('Your cart is empty.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: const Text('OK'),
                  ),
                ],
              );
            }

            // Build a list of Widgets showing each item’s summary
            final itemWidgets = _cartItems.map((item) {
              final unitPrice = item.productPrice * (1 - item.productDiscount / 100);
              final lineTotal = unitPrice * item.quantity;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        item.productName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text('x${item.quantity}', textAlign: TextAlign.center),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Rs.${unitPrice.toStringAsFixed(2)}',
                        textAlign: TextAlign.right,
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Rs.${lineTotal.toStringAsFixed(2)}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(color: Colors.purple),
                      ),
                    ),
                  ],
                ),
              );
            }).toList();

            // Grand total
            final grandTotal = _cartTotal;

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: const Text('Order Summary'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // List each item
                    ...itemWidgets,
                    const Divider(thickness: 1, height: 24),
                    Row(
                      children: [
                        const Expanded(
                          flex: 3,
                          child: Text(
                            'Total',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const Expanded(flex: 1, child: SizedBox()),
                        const Expanded(flex: 2, child: SizedBox()),
                        Expanded(
                          flex: 2,
                          child: Text(
                            'Rs.${grandTotal.toStringAsFixed(2)}',
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold, color: Colors.purple),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: confirming
                  // While the HTTP request is in progress, show a loading indicator
                  ? [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Row(
                          children: const [
                            Expanded(
                              child: Center(child: CircularProgressIndicator()),
                            ),
                          ],
                        ),
                      ),
                    ]
                  // Step 2 actions: Cancel (close) and Confirm Purchase (call /checkout)
                  : [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(color: Colors.purple),
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () async {
                          setState(() {
                            confirming = true;
                          });

                          // 1) Call the /checkout endpoint
                          final prefs = await SharedPreferences.getInstance();
                          final token = prefs.getString('token');
                          if (token == null) {
                            setState(() {
                              confirming = false;
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please log in first.')),
                            );
                            Navigator.of(dialogContext).pop();
                            return;
                          }

                          final url = Uri.parse('http://localhost:3000/checkout');
                          final headers = {
                            'Content-Type': 'application/json',
                            'Accept': 'application/json',
                            'Authorization': 'Bearer $token',
                          };

                          try {
                            final response = await http.post(url, headers: headers);

                            if (response.statusCode == 200) {
                              final resBody = json.decode(response.body);
                              if (resBody['success'] == true) {
                                // Clear local cart list and show success
                                setState(() {
                                  confirming = false;
                                });
                                Navigator.of(dialogContext).pop();
                                setState(() {
                                  _cartItems.clear();
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      resBody['message'] ??
                                          'Checkout complete! Your order has been placed.',
                                    ),
                                  ),
                                );
                              } else {
                                setState(() {
                                  confirming = false;
                                });
                                Navigator.of(dialogContext).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(resBody['message'] ?? 'Checkout failed.'),
                                  ),
                                );
                              }
                            } else {
                              setState(() {
                                confirming = false;
                              });
                              Navigator.of(dialogContext).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Server error: ${response.statusCode}'),
                                ),
                              );
                            }
                          } catch (e) {
                            setState(() {
                              confirming = false;
                            });
                            Navigator.of(dialogContext).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $e')),
                            );
                          }
                        },
                        child: const Text('Confirm Purchase'),
                      ),
                    ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                )
              : _cartItems.isEmpty
                  ? const Center(
                      child: Text(
                        'Your cart is empty.',
                        style: TextStyle(fontSize: 18),
                      ),
                    )
                  : Column(
                      children: [
                        Expanded(
                          child: ListView.separated(
                            padding: const EdgeInsets.all(12),
                            itemCount: _cartItems.length,
                            separatorBuilder: (context, index) =>
                                const Divider(height: 20),
                            itemBuilder: (context, index) {
                              final item = _cartItems[index];
                              final hasDiscount = item.productDiscount > 0;
                              final discountedPrice = item.productPrice *
                                  (1 - item.productDiscount / 100);

                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Product Image (if available)
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: item.productImage != null
                                        ? Image.network(
                                            item.productImage!,
                                            width: 80,
                                            height: 80,
                                            fit: BoxFit.cover,
                                          )
                                        : Container(
                                            width: 80,
                                            height: 80,
                                            color: Colors.grey[300],
                                            child: const Icon(
                                                Icons.image_not_supported),
                                          ),
                                  ),

                                  const SizedBox(width: 12),

                                  // Name, Price & Quantity
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.productName,
                                          style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 4),
                                        hasDiscount
                                            ? Row(children: [
                                                Text(
                                                  'Rs.${discountedPrice.toStringAsFixed(2)}',
                                                  style: const TextStyle(
                                                      color: Colors.redAccent,
                                                      fontWeight:
                                                          FontWeight.bold),
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  'Rs.${item.productPrice.toStringAsFixed(2)}',
                                                  style: const TextStyle(
                                                      color: Colors.grey,
                                                      decoration:
                                                          TextDecoration
                                                              .lineThrough),
                                                ),
                                                const SizedBox(width: 6),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                          horizontal: 4,
                                                          vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: Colors.redAccent,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            4),
                                                  ),
                                                  child: Text(
                                                    '-${item.productDiscount}%',
                                                    style: const TextStyle(
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 12),
                                                  ),
                                                ),
                                              ])
                                            : Text(
                                                'Rs.${item.productPrice.toStringAsFixed(2)}',
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Quantity: ${item.quantity}',
                                          style:
                                              const TextStyle(fontSize: 14),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Delete Button
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.redAccent,
                                    ),
                                    onPressed: () {
                                      _removeFromCart(item.productId);
                                    },
                                  ),
                                ],
                              );
                            },
                          ),
                        ),

                        // Bottom bar: Total and Checkout button
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 8),
                            ],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Total',
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Rs.${_cartTotal.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.purple),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    _showOrderSummaryAndCheckout(context);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.purple,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8)),
                                  ),
                                  child: const Text(
                                    'Checkout',
                                    style: TextStyle(fontSize: 18),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
    );
  }
}
