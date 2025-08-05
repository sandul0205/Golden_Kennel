// lib/pages/diet_plan_viewer.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class DietPlanViewer extends StatefulWidget {
  const DietPlanViewer({Key? key}) : super(key: key);
  @override
  State<DietPlanViewer> createState() => _DietPlanViewerState();
}

class _DietPlanViewerState extends State<DietPlanViewer> {
  bool _loading = true;
  List<DietPlan> _plans = [];

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  Future<String?> _token() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> _loadPlans() async {
    setState(() => _loading = true);
    final token = await _token();
    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in first')),
      );
      setState(() {
        _plans = [];
        _loading = false;
      });
      return;
    }

    final resp = await http.get(
      Uri.parse('http://localhost:3000/dietplan'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (resp.statusCode == 200) {
      final data = json.decode(resp.body) as Map<String, dynamic>;
      setState(() {
        _plans = (data['plans'] as List)
            .map((e) => DietPlan.fromJson(e as Map<String, dynamic>))
            .toList();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error ${resp.statusCode} loading plans')),
      );
      setState(() => _plans = []);
    }

    setState(() => _loading = false);
  }

  Future<void> _showEditDialog({DietPlan? existing}) async {
    final ctrl = TextEditingController(text: existing?.foodList ?? '');
    final isNew = existing == null;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isNew ? 'New Diet Plan' : 'Edit Diet Plan'),
        content: TextField(
          controller: ctrl,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Food List',
            hintText: 'e.g. Dry kibble (morning), Wet pâté (evening)',
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () { Navigator.pop(context); },
          ),
          ElevatedButton(
            child: Text(isNew ? 'Create' : 'Save'),
            onPressed: () async {
              final text = ctrl.text.trim();
              if (text.length < 3) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Enter at least 3 chars')),
                );
                return;
              }

              final token = await _token();
              if (token == null) return;

              final uri = isNew
                  ? Uri.parse('http://localhost:3000/dietplan')
                  : Uri.parse('http://localhost:3000/dietplan/${existing.dietId}');
              final method = isNew ? 'POST' : 'PUT';

              final response = await (method == 'POST'
                  ? http.post(uri,
                      headers: {
                        'Content-Type': 'application/json',
                        'Authorization': 'Bearer $token'
                      },
                      body: json.encode({'foodList': text}))
                  : http.put(uri,
                      headers: {
                        'Content-Type': 'application/json',
                        'Authorization': 'Bearer $token'
                      },
                      body: json.encode({'foodList': text})));

              final body = json.decode(response.body) as Map<String, dynamic>;
              if (response.statusCode == 200 && body['success'] == true) {
                Navigator.pop(context);
                _loadPlans();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(body['message'] ?? 'Error')),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> _deletePlan(int dietId) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this plan?'),
        actions: [
          TextButton(child: const Text('Cancel'), onPressed: () => Navigator.pop(context, false)),
          ElevatedButton(child: const Text('Delete'), onPressed: () => Navigator.pop(context, true)),
        ],
      ),
    );
    if (sure != true) return;

    final token = await _token();
    if (token == null) return;

    final resp = await http.delete(
      Uri.parse('http://localhost:3000/dietplan/$dietId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    final body = json.decode(resp.body) as Map<String, dynamic>;
    if (resp.statusCode == 200 && body['success'] == true) {
      _loadPlans();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(body['message'] ?? 'Delete failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Weekly Diet Plan"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Stack(
                    children: [
                      Image.asset(
                        'assets/dietView.jpg',
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.cover,
                      ),
                      Container(
                        width: double.infinity,
                        height: 200,
                        color: Colors.black.withOpacity(0.4),
                        alignment: Alignment.center,
                        child: const Text(
                          'My Weekly Diet',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                if (_plans.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Text(
                        'No diet plans yet.\nTap + to add one.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                        ),
                      ),
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) {
                        final plan = _plans[i];
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          child: Card(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            elevation: 3,
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(16),
                              title: Text(
                                'Plan #${plan.dietId}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(plan.foodList),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.blue),
                                    onPressed: () => _showEditDialog(existing: plan),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _deletePlan(plan.dietId),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      childCount: _plans.length,
                    ),
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
        onPressed: () => _showEditDialog(),
      ),
    );
  }
}

class DietPlan {
  final int dietId;
  final int petId;
  final String foodList;

  DietPlan({
    required this.dietId,
    required this.petId,
    required this.foodList,
  });

  factory DietPlan.fromJson(Map<String, dynamic> json) => DietPlan(
        dietId: json['dietId'] as int,
        petId: json['petId'] as int,
        foodList: json['foodList'] as String,
      );
}
