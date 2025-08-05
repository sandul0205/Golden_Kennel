import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});
  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<dynamic> _notes = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final petId = prefs.getInt('petId');
      final token = prefs.getString('token') ?? '';

      if (petId == null) {
        setState(() {
          _error = "No pet selected.";
          _loading = false;
        });
        return;
      }

      final url = Uri.parse('http://localhost:3000/pets/$petId/notifications');
      final resp = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (resp.statusCode == 200) {
        final body = json.decode(resp.body);
        setState(() {
          _notes = body['notifications'] ?? [];
          _loading = false;
        });
      } else {
        setState(() {
          _error = "Server Error: ${resp.statusCode}";
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = "Error: $e";
        _loading = false;
      });
    }
  }

  Future<void> _markAsRead(int nid) async {
    final prefs = await SharedPreferences.getInstance();
    final petId = prefs.getInt('petId');
    final token = prefs.getString('token') ?? '';

    final url = Uri.parse(
      'http://localhost:3000/pets/$petId/notifications/$nid/read',
    );

    final resp = await http.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (resp.statusCode == 200) {
      _fetchNotifications();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error marking read: ${resp.statusCode}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
    title: const Text('Notifications'),
    backgroundColor: Colors.purple.shade700,
    foregroundColor: Colors.white,
    elevation: 4,
    centerTitle: true,
  ),
  backgroundColor: Colors.grey.shade100,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _notes.isEmpty
                  ? const Center(child: Text("No notifications."))
                  : ListView.builder(
                      itemCount: _notes.length,
                      itemBuilder: (_, i) {
                        final note = _notes[i];
                        final nid = note['notificationId'] as int;
                        final checked = note['checked'] == 1;
                        return ListTile(
                          leading: checked
                              ? const Icon(Icons.done, color: Colors.grey)
                              : const Icon(Icons.new_releases, color: Colors.red),
                          title: Text(note['title'] ?? ""),
                          subtitle: Text(note['message'] ?? ""),
                          trailing: checked
                              ? null
                              : TextButton(
                                  child: const Text("Mark read"),
                                  onPressed: () => _markAsRead(nid),
                                ),
                        );
                      },
                    ),
    );
  }
}
