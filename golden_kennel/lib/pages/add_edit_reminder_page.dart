// lib/pages/add_edit_reminder_page.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'reminders_page.dart';

class AddEditReminderPage extends StatefulWidget {
  final Reminder? reminder;
  const AddEditReminderPage({super.key, this.reminder});

  @override
  State<AddEditReminderPage> createState() => _AddEditReminderPageState();
}

class _AddEditReminderPageState extends State<AddEditReminderPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _reasonCtrl;
  DateTime? _date;
  TimeOfDay? _time;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _reasonCtrl = TextEditingController(text: widget.reminder?.reason ?? '');
    if (widget.reminder != null) {
      _date = DateTime.parse(widget.reminder!.date);
      final parts = widget.reminder!.time.split(':');
      _time = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    }
  }

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<String?> _token() async =>
      (await SharedPreferences.getInstance()).getString('token');

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _date == null || _time == null) {
      setState(() => _error = 'All fields are required');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });

    final token = await _token();
    if (token == null) {
      setState(() {
        _error = 'Please log in';
        _submitting = false;
      });
      return;
    }

    final dateStr = DateFormat('yyyy-MM-dd').format(_date!);
    final hh = _time!.hour.toString().padLeft(2, '0');
    final mm = _time!.minute.toString().padLeft(2, '0');
    final timeStr = '$hh:$mm';

    final isNew = widget.reminder == null;
    final uri = isNew
        ? Uri.parse('http://localhost:3000/reminders')
        : Uri.parse('http://localhost:3000/reminders/${widget.reminder!.id}');

    final resp = await (isNew
        ? http.post(uri,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token'
            },
            body: json.encode({
              'reason': _reasonCtrl.text.trim(),
              'reminderDate': dateStr,
              'reminderTime': timeStr
            }))
        : http.put(uri,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token'
            },
            body: json.encode({
              'reason': _reasonCtrl.text.trim(),
              'reminderDate': dateStr,
              'reminderTime': timeStr
            })));

    final data = json.decode(resp.body);
    if (resp.statusCode == 200 && data['success'] == true) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _error = data['message'] ?? 'Failed';
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.reminder == null ? 'New Reminder' : 'Edit Reminder';
    final dateLabel = _date == null
        ? 'Pick date'
        : DateFormat('MMM dd, yyyy').format(_date!);
    final timeLabel = _time == null
        ? 'Pick time'
        : _time!.format(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        elevation: 0,
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Reason Input
                      Text(
                        'Reason',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _reasonCtrl,
                        key: const Key('reasonField'),
                        decoration: InputDecoration(
                          hintText: 'Enter reason for reminder',
                          prefixIcon: Icon(Icons.edit),
                          filled: true,
                          fillColor: Colors.grey[100],
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        validator: (v) => (v == null || v.trim().length < 3)
                            ? 'Min 3 characters required'
                            : null,
                      ),
                      const SizedBox(height: 24),

                      // Date & Time Pickers
                      Text(
                        'Schedule',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Card(
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            ListTile(
                              leading: Icon(Icons.calendar_today_outlined),
                              title: Text(dateLabel),
                              trailing: Icon(Icons.arrow_drop_down),
                              onTap: _pickDate,
                            ),
                            Divider(height: 1),
                            ListTile(
                              leading: Icon(Icons.access_time_outlined),
                              title: Text(timeLabel),
                              trailing: Icon(Icons.arrow_drop_down),
                              onTap: _pickTime,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 32),

                // Submit Button
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _submitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 2,
                    ),
                    child: _submitting
                        ? CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation(
                                Colors.white),
                          )
                        : Text(
                            widget.reminder == null ? 'Create' : 'Save',
                            style: TextStyle(fontSize: 16),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
