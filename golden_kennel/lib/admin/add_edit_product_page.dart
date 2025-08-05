// lib/pages/add_edit_product_page.dart

import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../models/store_model.dart';

class AddEditProductPage extends StatefulWidget {
  final StoreModel? product;
  const AddEditProductPage({Key? key, this.product}) : super(key: key);

  @override
  State<AddEditProductPage> createState() => _AddEditProductPageState();
}

class _AddEditProductPageState extends State<AddEditProductPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  late TextEditingController _nameCtrl, _qtyCtrl, _priceCtrl, _descCtrl;

  String? _petType;
  double _discount = 0.0;
  bool _saving = false;

  // Image pick/upload state
  File? _pickedMobileImage;
  PlatformFile? _pickedWebFile;
  String? _uploadedImageUrl;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _qtyCtrl = TextEditingController(text: p?.qty.toString() ?? '');
    _priceCtrl =
        TextEditingController(text: p?.price.toStringAsFixed(2) ?? '');
    _descCtrl = TextEditingController(text: p?.description ?? '');
    _petType = p?.petType;
    _discount = p?.discount.toDouble() ?? 0.0;
    _uploadedImageUrl = p?.image;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    if (kIsWeb) {
      final res =
          await FilePicker.platform.pickFiles(type: FileType.image);
      if (res == null) return;
      setState(() => _pickedWebFile = res.files.single);
    } else {
      final img =
          await _picker.pickImage(source: ImageSource.gallery);
      if (img == null) return;
      setState(() => _pickedMobileImage = File(img.path));
    }
  }

  Widget _buildImageField() {
    Widget preview;

    if (kIsWeb && _pickedWebFile?.bytes != null) {
      preview = Image.memory(
        _pickedWebFile!.bytes!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.broken_image, size: 48),
      );
    } else if (!kIsWeb && _pickedMobileImage != null) {
      preview = Image.file(
        _pickedMobileImage!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.broken_image, size: 48),
      );
    } else if (_uploadedImageUrl != null && _uploadedImageUrl!.isNotEmpty) {
      preview = Image.network(
        _uploadedImageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.broken_image, size: 48),
      );
    } else {
      preview = const Icon(Icons.photo, size: 48, color: Colors.grey);
    }

    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.hardEdge,
        child: Stack(
          fit: StackFit.expand,
          children: [
            preview,
            Container(
              color: Colors.black26,
              alignment: Alignment.center,
              child: const Text(
                'Tap to select\nproduct image',
                style: TextStyle(color: Colors.white70, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _petType == null) {
      if (_petType == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a pet type')),
        );
      }
      return;
    }
    setState(() => _saving = true);

    // 1) Upload image if picked
    if (_pickedMobileImage != null || _pickedWebFile != null) {
      final uri = Uri.parse('http://localhost:3000/upload_product_image');
      final req = http.MultipartRequest('POST', uri);

      if (kIsWeb && _pickedWebFile != null) {
        req.files.add(
          http.MultipartFile.fromBytes(
            'image',
            _pickedWebFile!.bytes!,
            filename: _pickedWebFile!.name,
          ),
        );
      } else if (!kIsWeb && _pickedMobileImage != null) {
        req.files.add(
          await http.MultipartFile.fromPath(
            'image',
            _pickedMobileImage!.path,
          ),
        );
      }

      final streamed = await req.send();
      final resStream = await http.Response.fromStream(streamed);
      final body = json.decode(resStream.body);

      if (resStream.statusCode == 200 && body['success'] == true) {
        _uploadedImageUrl = body['url'] as String?;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(body['message'] ?? 'Image upload failed'),
          ),
        );
        setState(() => _saving = false);
        return;
      }
    }

    // 2) Build JSON payload
    final payload = <String, dynamic>{
      'name': _nameCtrl.text.trim(),
      'qty': int.parse(_qtyCtrl.text.trim()),
      'price': double.parse(_priceCtrl.text.trim()),
      'description':
          _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      'image': _uploadedImageUrl,
      'discount': _discount.toInt(),
      'petType': _petType,
    };

    // 3) POST or PUT
    final isNew = widget.product == null;
    final uri = isNew
        ? Uri.parse('http://localhost:3000/admin/products')
        : Uri.parse(
            'http://localhost:3000/admin/products/${widget.product!.productId}');
    final response = isNew
        ? await http.post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode(payload),
          )
        : await http.put(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode(payload),
          );

    final result = json.decode(response.body);
    if (response.statusCode == 200 && result['success'] == true) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Save failed')),
      );
    }

    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final types = ['Dog', 'Cat', 'Bird', 'Fish', 'Rabbit'];
    final isNew = widget.product == null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isNew ? 'Add Product' : 'Edit Product'),
      ),
      body: _saving
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildImageField(),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(labelText: 'Name *'),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _qtyCtrl,
                      decoration: const InputDecoration(labelText: 'Qty *'),
                      keyboardType: TextInputType.number,
                      validator: (v) =>
                          int.tryParse(v ?? '') == null ? 'Invalid' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _priceCtrl,
                      decoration: const InputDecoration(labelText: 'Price *'),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) =>
                          double.tryParse(v ?? '') == null ? 'Invalid' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _descCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Description'),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _petType,
                      decoration:
                          const InputDecoration(labelText: 'Pet Type *'),
                      items: types
                          .map((t) =>
                              DropdownMenuItem(value: t, child: Text(t)))
                          .toList(),
                      onChanged: (v) => setState(() => _petType = v),
                      validator: (v) => v == null ? 'Select one' : null,
                    ),
                    const SizedBox(height: 16),
                    Text('Discount: ${_discount.toInt()}%'),
                    Slider(
                      min: 0,
                      max: 100,
                      divisions: 20,
                      label: _discount.toInt().toString(),
                      value: _discount,
                      onChanged: (v) => setState(() => _discount = v),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _save,
                      child: Text(isNew ? 'Create' : 'Save'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
