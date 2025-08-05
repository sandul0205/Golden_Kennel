// lib/pages/dietPlanPage.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class DietPlanPage extends StatefulWidget {
  const DietPlanPage({Key? key}) : super(key: key);

  @override
  State<DietPlanPage> createState() => _DietPlanPageState();
}

class _DietPlanPageState extends State<DietPlanPage> {
  final _foodController = TextEditingController();
  bool _loading = true;
  bool _submitting = false;

  List<Pet> _pets = [];
  Pet? _selectedPet;

  @override
  void initState() {
    super.initState();
    _fetchPets();
  }

  Future<void> _fetchPets() async {
    setState(() => _loading = true);
    try {
      final resp = await http.get(Uri.parse('http://localhost:3000/pets'));
      if (resp.statusCode == 200) {
        final data = json.decode(resp.body) as Map<String, dynamic>;
        final list = (data['pets'] as List)
            .map((e) => Pet.fromJson(e as Map<String, dynamic>))
            .toList();
        setState(() {
          _pets = list;
          if (list.isNotEmpty) _selectedPet = list.first;
        });
      } else {
        _showSnack('Error loading pets: ${resp.statusCode}');
      }
    } catch (e) {
      _showSnack('Network error: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _saveDiet() async {
    if (_selectedPet == null || _foodController.text.trim().isEmpty) {
      _showSnack('Please select a pet and enter food list');
      return;
    }
    setState(() => _submitting = true);
    try {
      final body = json.encode({
        'petId': _selectedPet!.petId,
        'foodList': _foodController.text.trim(),
      });
      final resp = await http.post(
        Uri.parse('http://localhost:3000/adminDietplan'),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );
      if (resp.statusCode == 200) {
        final data = json.decode(resp.body) as Map<String, dynamic>;
        _showSnack(data['message'] ?? 'Diet plan saved');
        _foodController.clear();
      } else {
        _showSnack('Error saving: ${resp.statusCode}');
      }
    } catch (e) {
      _showSnack('Network error: $e');
    } finally {
      setState(() => _submitting = false);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Diet Plan'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Pet Selector
                    Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        child: DropdownButtonFormField<Pet>(
                          value: _selectedPet,
                          decoration: const InputDecoration(
                            labelText: 'Select Pet',
                            border: InputBorder.none,
                          ),
                          items: _pets.map((pet) {
                            return DropdownMenuItem(
                              value: pet,
                              child: Text(pet.name, style: const TextStyle(fontSize: 16)),
                            );
                          }).toList(),
                          onChanged: (pet) => setState(() {
                            _selectedPet = pet;
                          }),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Food List Input
                    Expanded(
                      child: Card(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: TextFormField(
                            controller: _foodController,
                            decoration: const InputDecoration(
                              labelText: 'Food List',
                              hintText: 'e.g. Chicken, Rice, Vegetables',
                              border: OutlineInputBorder(),
                            ),
                            maxLines: null,
                            expands: true,
                            keyboardType: TextInputType.multiline,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Save Button
                    SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.save),
                        label: Text(
                          _submitting ? 'Saving...' : 'Save Diet Plan',
                          style: const TextStyle(fontSize: 16),
                        ),
                        onPressed: _submitting ? null : _saveDiet,
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          elevation: 3,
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

class Pet {
  final int petId;
  final String name;
  final String type;

  Pet({required this.petId, required this.name, required this.type});

  factory Pet.fromJson(Map<String, dynamic> json) => Pet(
        petId: json['petId'] as int,
        name: json['name'] as String,
        type: json['type'] as String,
      );
}
