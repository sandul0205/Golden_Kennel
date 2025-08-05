// lib/pages/add_diet_plan_page.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AddDietPlanPage extends StatefulWidget {
  const AddDietPlanPage({Key? key}) : super(key: key);

  @override
  State<AddDietPlanPage> createState() => _AddDietPlanPageState();
}

class _AddDietPlanPageState extends State<AddDietPlanPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _foodCtrl = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _foodCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _submitting = true;
      _error = null;
    });

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) {
      setState(() {
        _error = 'Login required.';
        _submitting = false;
      });
      return;
    }

    final response = await http.post(
      Uri.parse('http://localhost:3000/dietplan'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'foodList': _foodCtrl.text.trim(),
      }),
    );

    final body = json.decode(response.body) as Map<String, dynamic>;
    if (response.statusCode == 200 && body['success'] == true) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _error = body['message'] ?? 'Failed to add plan.';
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Diet Plan'),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _submitting
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _foodCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Food List *',
                        hintText:
                            'e.g. Dry kibble (morning), Wet pâté (evening)',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                      validator: (v) {
                        if (v == null || v.trim().length < 3) {
                          return 'Please enter at least 3 characters.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    if (_error != null)
                      Text(_error!,
                          style:
                              const TextStyle(color: Colors.red, fontSize: 14)),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: _submit,
                        child: const Text(
                          'Save Diet Plan',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
