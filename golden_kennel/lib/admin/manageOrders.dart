import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class Order {
  final int    orderId, petId, productId, quantity;
  final double priceAtSale;
  final String orderDate, petName, productName;

  Order({
    required this.orderId,
    required this.petId,
    required this.productId,
    required this.quantity,
    required this.priceAtSale,
    required this.orderDate,
    required this.petName,
    required this.productName,
  });

  factory Order.fromJson(Map<String, dynamic> j) => Order(
        orderId:     j['orderId'],
        petId:       j['petId'],
        petName:     j['petName'],
        productId:   j['productId'],
        productName: j['productName'],
        quantity:    j['quantity'],
        priceAtSale: (j['priceAtSale'] as num).toDouble(),
        orderDate:   j['orderDate'],
      );
}

class OrderService {
  static const _base = 'http://localhost:3000';

  static Future<List<Order>> fetchOrders() async {
    final r = await http.get(Uri.parse('$_base/admin/orders'));
    if (r.statusCode == 200) {
      final list = jsonDecode(r.body)['orders'] as List;
      return list.map((e) => Order.fromJson(e)).toList();
    }
    throw Exception('fetchOrders failed: ${r.statusCode}');
  }

  static Future<void> acceptOrder(int id) async {
    final r = await http.post(Uri.parse('$_base/admin/orders/$id/accept'));
    if (r.statusCode == 200) return;
    if (r.statusCode == 400) {
      final msg = jsonDecode(r.body)['message'] ?? 'Accept failed';
      throw Exception(msg);
    }
    throw Exception('acceptOrder failed: ${r.statusCode}');
  }

  static Future<void> rejectOrder(int id) async {
    final r = await http.delete(Uri.parse('$_base/admin/orders/$id'));
    if (r.statusCode == 200) return;
    throw Exception('rejectOrder failed: ${r.statusCode}');
  }
}

class ManageOrdersPage extends StatefulWidget {
  @override
  _ManageOrdersPageState createState() => _ManageOrdersPageState();
}

class _ManageOrdersPageState extends State<ManageOrdersPage> {
  List<Order> _orders = [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await OrderService.fetchOrders();
      setState(() => _orders = list);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future _onAccept(int orderId) async {
    try {
      await OrderService.acceptOrder(orderId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order #$orderId accepted')),
      );
      _load();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Accept failed: $e')),
      );
    }
  }

  Future _onReject(int orderId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Reject order #$orderId?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true ), child: Text('Reject')),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await OrderService.rejectOrder(orderId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order #$orderId rejected')),
      );
      _load();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Reject failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
      appBar: AppBar(title: Text('Manage Orders')),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Error: $_error'))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    itemCount: _orders.length,
                    itemBuilder: (_, i) {
                      final o = _orders[i];
                      return Card(
                        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ListTile(
                          title: Text('Order #${o.orderId}'),
                          subtitle: Text(
                            'Pet: ${o.petName}  •  Product: ${o.productName}\n'
                            'Qty: ${o.quantity}  •  Price: \$${o.priceAtSale.toStringAsFixed(2)}\n'
                            'Date: ${o.orderDate}',
                          ),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.check, color: Colors.green),
                                onPressed: () => _onAccept(o.orderId),
                              ),
                              IconButton(
                                icon: Icon(Icons.close, color: Colors.red),
                                onPressed: () => _onReject(o.orderId),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
