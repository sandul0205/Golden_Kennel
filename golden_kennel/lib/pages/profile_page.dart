import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:golden_kennel/models/pet_model.dart';
import 'package:golden_kennel/pages/edit_profile.dart';
import 'package:golden_kennel/pages/login_page.dart';
import 'package:golden_kennel/pages/settings.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  PetModel? pet;
  bool isLoading = true;
  String? error;

  XFile? _pickedFile;
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

  Future<void> fetchUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final petId = prefs.getInt('petId');

    if (token == null || petId == null) {
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
      return;
    }

    try {
      final resp = await http.post(
        Uri.parse('http://localhost:3000/pet_data'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'petId': petId}),
      );

      if (resp.statusCode == 200) {
        final data = json.decode(resp.body);
        if (data['success'] == true && data['pet'] != null) {
          setState(() {
            pet = PetModel.fromJson(data['pet']);
            isLoading = false;
            error = null;
          });
        } else {
          setState(() {
            error = data['message'] ?? 'Pet not found.';
            isLoading = false;
          });
        }
      } else if (resp.statusCode == 401 || resp.statusCode == 403) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Session expired. Please login again.')),
        );
        await prefs.clear();
        await Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
        );
        return;
      } else {
        setState(() {
          error = 'Failed to fetch pet data: ${resp.statusCode}';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = 'Error occurred: $e';
        isLoading = false;
      });
    }
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    setState(() {
      _pickedFile = picked;
      if (!kIsWeb) _selectedImage = File(picked.path);
    });

    await _uploadProfilePicture();
  }

  Future<void> _uploadProfilePicture() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final petId = prefs.getInt('petId');
    if (token == null || petId == null) {
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
      return;
    }

    final uri = Uri.parse('http://localhost:3000/update_profile_picture');
    final req = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = 'Bearer $token'
      ..fields['petId'] = petId.toString();

    if (kIsWeb) {
      final bytes = await _pickedFile!.readAsBytes();
      final name = path.basename(_pickedFile!.path);
      req.files.add(
        http.MultipartFile.fromBytes('profilePic', bytes, filename: name),
      );
    } else {
      req.files.add(
        await http.MultipartFile.fromPath('profilePic', _selectedImage!.path),
      );
    }

    final res = await req.send();
    if (res.statusCode == 200) {
      await fetchUserData();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile picture updated successfully')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed: ${res.statusCode}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (error != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('My Profile'),
          backgroundColor: Colors.deepPurple,
          centerTitle: true,
        ),
        body: Center(
          child: Text(error!, style: const TextStyle(color: Colors.red, fontSize: 16)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundImage: _pickedFile != null
                      ? (kIsWeb
                          ? NetworkImage(_pickedFile!.path)
                          : FileImage(_selectedImage!)) as ImageProvider
                      : (pet!.profilePic != null
                          ? NetworkImage(pet!.profilePic!)
                          : const AssetImage('assets/user.jpg')) as ImageProvider,
                  backgroundColor: Colors.white,
                ),
                InkWell(
                  onTap: _pickImage,
                  child: const CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.purple,
                    child: Icon(Icons.camera_alt, color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Full details card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.pets, color: Colors.purple),
                      title: Text(pet!.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Type: ${pet!.type}, Breed: ${pet!.breed}'),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.cake, color: Colors.purple),
                      title: Text('Age: ${pet!.age} years'),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.wc, color: Colors.purple),
                      title: Text('Gender: ${pet!.gender}'),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.person, color: Colors.purple),
                      title: Text('Owner: ${pet!.ownerName}'),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.email, color: Colors.purple),
                      title: Text(pet!.email),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.phone, color: Colors.purple),
                      title: Text(pet!.phone),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.fitness_center, color: Colors.purple),
                      title: Text('Suitable Weight: ${pet!.suitableWeight} kg'),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.edit, color: Colors.blue),
                    title: const Text('Edit Profile'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const EditProfile()),
                      ).then((_) => fetchUserData());
                    },
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.payment, color: Colors.green),
                    title: const Text('Payment Details'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {},
                  ),
                  const Divider(),
                  ListTile(
                    leading: Icon(Icons.settings, color: Colors.grey[700]),
                    title: const Text('Settings'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const Settings()),
                      );
                    },
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: const Text('Logout'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginPage()),
                      );
                    },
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
