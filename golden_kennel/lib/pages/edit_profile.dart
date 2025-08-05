// lib/pages/edit_profile_page.dart

import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:golden_kennel/models/pet_model.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({Key? key}) : super(key: key);

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  final _formKey = GlobalKey<FormState>();
  final _nameController             = TextEditingController();
  final _emailController            = TextEditingController();
  final _phoneController            = TextEditingController();
  final _breedController            = TextEditingController();
  final _ageController              = TextEditingController();
  final _genderController           = TextEditingController();
  final _typeController             = TextEditingController();
  final _ownerNameController        = TextEditingController();
  final _suitableWeightController   = TextEditingController();
  final _passwordController         = TextEditingController();

  bool _loading = true;
  int? _petId;
  SharedPreferences? _prefs;
  String? _profilePicUrl;
  File? _newImage;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _fetchPetData();
  }

  Future<void> _fetchPetData() async {
    setState(() => _loading = true);
    try {
      _prefs = await SharedPreferences.getInstance();
      final token = _prefs!.getString('token');
      _petId = _prefs!.getInt('petId');
      if (token == null || _petId == null) {
        _showError('Missing credentials – please login again.');
        Navigator.pushReplacementNamed(context, '/login');
        return;
      }

      final res = await http.post(
        Uri.parse('http://localhost:3000/pet_data'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'petId': _petId}),
      );

      final body = json.decode(res.body);
      if (res.statusCode == 200 && body['success'] == true && body['pet'] != null) {
        final pet = PetModel.fromJson(body['pet']);
        _populateFields(pet);
      } else if (res.statusCode == 401 || res.statusCode == 403) {
        await _prefs!.clear();
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        _showError(body['message'] ?? 'Error ${res.statusCode} fetching profile');
      }
    } catch (e) {
      _showError('Network error: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _populateFields(PetModel pet) {
    _nameController.text          = pet.name;
    _emailController.text         = pet.email;
    _phoneController.text         = pet.phone;
    _breedController.text         = pet.breed;
    _ageController.text           = pet.age.toString();
    _genderController.text        = pet.gender;
    _typeController.text          = pet.type;
    _ownerNameController.text     = pet.ownerName;
    _suitableWeightController.text= pet.suitableWeight.toString();
    setState(() => _profilePicUrl = pet.profilePic);
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 600);
    if (picked != null) {
      if (kIsWeb) {
        setState(() => _profilePicUrl = picked.path);
      } else {
        setState(() => _newImage = File(picked.path));
      }
    }
  }

  Future<String?> _uploadImage() async {
    if (kIsWeb || _newImage == null) return null;
    final token = _prefs!.getString('token');
    final uri = Uri.parse('http://localhost:3000/update_profile_picture');
    final req = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = 'Bearer $token'
      ..files.add(await http.MultipartFile.fromPath('profilePic', _newImage!.path));
    final res = await req.send();
    if (res.statusCode == 200) {
      final data = json.decode(await res.stream.bytesToString());
      return data['profilePic'];
    }
    return null;
  }

  Future<void> _updatePetData() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final token = _prefs?.getString('token');
      if (token == null || _petId == null) throw 'Please login again.';
      final newPic = await _uploadImage();

      final payload = {
        'petId': _petId,
        'name': _nameController.text,
        'email': _emailController.text,
        'phone': _phoneController.text,
        'breed': _breedController.text,
        'age': int.tryParse(_ageController.text) ?? 0,
        'gender': _genderController.text,
        'type': _typeController.text,
        'ownerName': _ownerNameController.text,
        'suitableWeight': double.tryParse(_suitableWeightController.text) ?? 0.0,
        if (newPic != null) 'profilePic': newPic
      };
      if (_passwordController.text.isNotEmpty) {
        payload['password'] = _passwordController.text;
      }

      final res = await http.post(
        Uri.parse('http://localhost:3000/update_pet'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(payload),
      );

      final body = json.decode(res.body);
      if (res.statusCode == 200 && body['success'] == true) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Profile updated!')));
        Navigator.pop(context);
      } else {
        _showError(body['message'] ?? 'Error ${res.statusCode} updating profile');
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Pet Profile'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Profile Image
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundImage: kIsWeb
                              ? (_profilePicUrl != null
                                  ? NetworkImage(_profilePicUrl!)
                                  : const AssetImage('assets/pet_placeholder.png'))
                              : (_newImage != null
                                  ? FileImage(_newImage!)
                                  : (_profilePicUrl != null
                                      ? NetworkImage(_profilePicUrl!)
                                      : const AssetImage('assets/pet_placeholder.png'))),
                          backgroundColor: Colors.grey[200],
                        ),
                        Positioned(
                          bottom: 0,
                          right: 4,
                          child: InkWell(
                            onTap: _pickImage,
                            child: CircleAvatar(
                              radius: 16,
                              backgroundColor: Colors.white,
                              child: Icon(
                                Icons.camera_alt,
                                size: 18,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                    // Basic Info Card
                    Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text('Basic Info',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _nameController,
                              decoration: const InputDecoration(
                                  labelText: 'Name', prefixIcon: Icon(Icons.pets)),
                              validator: (v) =>
                                  (v == null || v.isEmpty) ? 'Enter name' : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _emailController,
                              decoration: const InputDecoration(
                                  labelText: 'Email', prefixIcon: Icon(Icons.email)),
                              keyboardType: TextInputType.emailAddress,
                              validator: (v) => (v != null && v.contains('@'))
                                  ? null
                                  : 'Enter valid email',
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _phoneController,
                              decoration: const InputDecoration(
                                  labelText: 'Phone', prefixIcon: Icon(Icons.phone)),
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                              maxLength: 10,
                              validator: (v) {
                                if (v == null ||
                                    !RegExp(r'^0\d{9}$').hasMatch(v)) {
                                  return 'Enter 10 digits starting with 0';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),
                    // Pet Details Card
                    Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text('Pet Details',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _breedController,
                              decoration: const InputDecoration(
                                  labelText: 'Breed', prefixIcon: Icon(Icons.info)),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _ageController,
                                    decoration: const InputDecoration(
                                        labelText: 'Age',
                                        prefixIcon: Icon(Icons.cake)),
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextFormField(
                                    controller: _genderController,
                                    decoration: const InputDecoration(
                                        labelText: 'Gender',
                                        prefixIcon: Icon(Icons.transgender)),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _typeController,
                                    decoration: const InputDecoration(
                                        labelText: 'Type',
                                        prefixIcon: Icon(Icons.category)),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextFormField(
                                    controller: _ownerNameController,
                                    decoration: const InputDecoration(
                                        labelText: 'Owner Name',
                                        prefixIcon: Icon(Icons.person)),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _suitableWeightController,
                              decoration: const InputDecoration(
                                  labelText: 'Suitable Weight (kg)',
                                  prefixIcon: Icon(Icons.fitness_center)),
                              keyboardType: TextInputType.number,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),
                    // Password Card
                    Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: TextFormField(
                          controller: _passwordController,
                          decoration: const InputDecoration(
                              labelText: 'New Password',
                              hintText: 'Leave blank to keep existing',
                              prefixIcon: Icon(Icons.lock)),
                          obscureText: true,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),
                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _updatePetData,
                        style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                            elevation: 3),
                        child: const Text('Save Changes',
                            style: TextStyle(fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
