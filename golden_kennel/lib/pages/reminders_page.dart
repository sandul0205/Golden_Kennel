// lib/pages/reminders_page.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'add_edit_reminder_page.dart';

class RemindersPage extends StatefulWidget {
  const RemindersPage({Key? key}) : super(key: key);
  @override
  State<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends State<RemindersPage> {
  bool _loading = true;
  String? _error;
  List<Reminder> _reminders = [];

  @override
  void initState() {
    super.initState();
    _fetchReminders();
  }

  Future<String?> _token() async =>
      (await SharedPreferences.getInstance()).getString('token');

  Future<void> _fetchReminders() async {
    setState(() { _loading = true; _error = null; });
    final token = await _token();
    if (token == null) {
      setState(() {
        _error = 'Please log in to see reminders';
        _loading = false;
      });
      return;
    }

    final resp = await http.get(
      Uri.parse('http://localhost:3000/reminders'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      },
    );

    if (resp.statusCode == 200) {
      final data = json.decode(resp.body);
      if (data['success'] == true) {
        setState(() {
          _reminders = (data['reminders'] as List)
              .map((e) => Reminder.fromJson(e))
              .toList();
        });
      } else {
        setState(() { _error = data['message'] ?? 'Failed to load'; });
      }
    } else {
      setState(() { _error = 'Server error: ${resp.statusCode}'; });
    }
    setState(() { _loading = false; });
  }

  Future<void> _delete(int id) async {
    final token = await _token();
    final resp = await http.delete(
      Uri.parse('http://localhost:3000/reminders/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      },
    );
    final data = json.decode(resp.body);
    if (resp.statusCode == 200 && data['success'] == true) {
      _fetchReminders();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data['message'] ?? 'Delete failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reminders')
          , backgroundColor: Colors.purple, foregroundColor: Colors.white),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
              : _reminders.isEmpty
                  ? const Center(child: Text('No reminders yet.\nTap + to add one.', textAlign: TextAlign.center))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _reminders.length,
                      itemBuilder: (ctx, i) {
                        final r = _reminders[i];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          child: ListTile(
                            leading: const Icon(Icons.alarm, color: Colors.orange),
                            title: Text(r.reason, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${r.date} • ${r.time}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () async {
                                    final edited = await Navigator.of(context)
                                        .push<bool>(MaterialPageRoute(
                                          builder: (_) => AddEditReminderPage(reminder: r),
                                        ));
                                    if (edited == true) _fetchReminders();
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _delete(r.id),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          final created = await Navigator.of(context)
              .push<bool>(MaterialPageRoute(builder: (_) => const AddEditReminderPage()));
          if (created == true) _fetchReminders();
        },
      ),
    );
  }
}

class Reminder {
  final int id;
  final String reason;
  final String date;  // e.g. "2025-06-14"
  final String time;  // e.g. "09:30"

  Reminder({
    required this.id,
    required this.reason,
    required this.date,
    required this.time,
  });

  factory Reminder.fromJson(Map<String, dynamic> json) => Reminder(
        id: json['reminderId'] as int,
        reason: json['reason'] as String,
        date: json['reminderDate'] as String,
        time: json['reminderTime']   as String,
      );
}
