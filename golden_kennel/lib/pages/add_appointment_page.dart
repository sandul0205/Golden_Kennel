// lib/pages/add_appointment_page.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class AddAppointmentPage extends StatefulWidget {
  const AddAppointmentPage({super.key});
  @override
  State<AddAppointmentPage> createState() => _AddAppointmentPageState();
}

class _AddAppointmentPageState extends State<AddAppointmentPage> {
  final _formKey = GlobalKey<FormState>();
  String? _service;
  String? _serviceType;
  DateTime? _date;
  TimeOfDay? _time;
  final _notesCtrl = TextEditingController();
  final _typeController = TextEditingController();
  bool _submitting = false;
  String? _error;

  final List<String> _services = [
    'Pet Day Care',
    'Pet Grooming',
    'Pet Gym',
    'Pet Breeding',
    'Vet',
  ];
  final Map<String, List<String>> _typeSuggestions = {
    'Pet Day Care': ['Half-Day', 'Full-Day', 'Overnight'],
    'Pet Grooming': ['Basic Wash', 'Full Groom', 'Nail Trim'],
    'Pet Gym': ['Light Exercise', 'Active Pup', 'Cardio Fun'],
    'Pet Breeding': ['Standard', 'Premium', 'Genetic Screening'],
    'Vet': ['Check-up', 'Vaccination', 'Emergency'],
  };

  @override
  void dispose() {
    _notesCtrl.dispose();
    _typeController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: ColorScheme.light(primary: Colors.orange),
        ),
        child: child!,
      ),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: ColorScheme.light(primary: Colors.orange),
        ),
        child: child!,
      ),
    );
    if (t != null) setState(() => _time = t);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() ||
        _date == null ||
        _time == null) {
      setState(() => _error = 'Please fill all required fields.');
      return;
    }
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

    final dateStr = DateFormat('yyyy-MM-dd').format(_date!);
    final hh = _time!.hour.toString().padLeft(2, '0');
    final mm = _time!.minute.toString().padLeft(2, '0');
    final timeStr = '$hh:$mm';

    final response = await http.post(
      Uri.parse('http://localhost:3000/appointments'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'service': _service,
        'serviceType': _serviceType,
        'preferred_date': dateStr,
        'preferred_time': timeStr,
        'notes': _notesCtrl.text.trim().isEmpty
            ? null
            : _notesCtrl.text.trim(),
      }),
    );

    final body = json.decode(response.body) as Map<String, dynamic>;
    if (response.statusCode == 200 && body['success'] == true) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _error = body['message'] ?? 'Failed to create appointment.';
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = _date == null
        ? 'mm/dd/yyyy'
        : DateFormat('MM/dd/yyyy').format(_date!);
    final timeLabel = _time == null ? '--:-- --' : _time!.format(context);
    final suggestions =
        _service != null ? _typeSuggestions[_service!]! : <String>[];

    return Scaffold(
      body: Stack(children: [
        // — Background image
        Positioned.fill(
          child: Image.asset(
            'assets/login_image.png',
            fit: BoxFit.cover,
          ),
        ),

        // — Centered Card
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // logo
                          Image.asset(
                            'assets/logo2.png',
                            height: 64,
                          ),
                          const SizedBox(height: 16),

                          // title
                          Text(
                            'Book an Appointment',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.purple.shade800,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Service dropdown
                          DropdownButtonFormField<String>(
                            decoration: InputDecoration(
                              labelText: 'Select a Service',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            items: _services
                                .map((s) => DropdownMenuItem(
                                      value: s,
                                      child: Text(s),
                                    ))
                                .toList(),
                            onChanged: (v) {
                              setState(() {
                                _service = v;
                                _serviceType = null;
                                _typeController.clear();
                              });
                            },
                            validator: (v) =>
                                v == null ? 'Please choose a service' : null,
                          ),
                          const SizedBox(height: 24),

                          // Service Type TypeAhead
                          TypeAheadFormField<String>(
                            textFieldConfiguration: TextFieldConfiguration(
                              controller: _typeController,
                              decoration: InputDecoration(
                                labelText: 'Service Type',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            suggestionsCallback: (pattern) {
                              return suggestions.where((s) => s
                                  .toLowerCase()
                                  .contains(pattern.toLowerCase()));
                            },
                            itemBuilder: (context, suggestion) => ListTile(
                              title: Text(suggestion),
                            ),
                            onSuggestionSelected: (suggestion) {
                              _typeController.text = suggestion;
                              _serviceType = suggestion;
                            },
                            validator: (val) {
                              if (val == null ||
                                  val.trim().isEmpty ||
                                  !suggestions.contains(val.trim())) {
                                return 'Please pick a valid type';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),

                          // Date & Time row
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _pickDate,
                                  icon: const Icon(Icons.calendar_today,
                                      color: Colors.purple),
                                  label: Text(dateLabel,
                                      style:
                                          const TextStyle(color: Colors.black54)),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Colors.purple),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 16),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _pickTime,
                                  icon: const Icon(Icons.access_time,
                                      color: Colors.purple),
                                  label: Text(timeLabel,
                                      style:
                                          const TextStyle(color: Colors.black54)),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Colors.purple),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 16),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Notes
                          TextFormField(
                            controller: _notesCtrl,
                            decoration: InputDecoration(
                              hintText: 'Any special requests?',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            maxLines: 4,
                          ),
                          const SizedBox(height: 24),

                          // Error message
                          if (_error != null)
                            Text(
                              _error!,
                              style: const TextStyle(color: Colors.red),
                              textAlign: TextAlign.center,
                            ),
                          if (_error != null) const SizedBox(height: 16),

                          // Submit button
                          SizedBox(
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _submitting ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange.shade700,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: _submitting
                                  ? const CircularProgressIndicator(
                                      color: Colors.white)
                                  : const Text(
                                      'Book Now',
                                      style: TextStyle(fontSize: 16),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Back link
                          GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: Text(
                              '← Back to Home',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.purple.shade800,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
