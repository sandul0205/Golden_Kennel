import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// Base URL for your API server
const String BASE_URL = 'http://localhost:3000';

class Appointment {
  final int id;
  final int petId;
  final String petName;
  final String service;
  final String serviceType;
  final String preferredDate;
  final String preferredTime;
  final String? notes;
  String status;

  Appointment({
    required this.id,
    required this.petId,
    required this.petName,
    required this.service,
    required this.serviceType,
    required this.preferredDate,
    required this.preferredTime,
    this.notes,
    required this.status,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['appointmentId'],
      petId: json['petId'],
      petName: json['petName'],
      service: json['service'],
      serviceType: json['serviceType'],
      preferredDate: json['preferred_date'],
      preferredTime: json['preferred_time'],
      notes: json['notes'],
      status: json['status'],
    );
  }
}

class ManageAppointmentsPage extends StatefulWidget {
  const ManageAppointmentsPage({Key? key}) : super(key: key);

  @override
  State<ManageAppointmentsPage> createState() => _ManageAppointmentsPageState();
}

class _ManageAppointmentsPageState extends State<ManageAppointmentsPage> {
  List<Appointment> _allAppointments = [];
  String _filterStatus = 'All';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchAppointments();
  }

  Future<void> _fetchAppointments() async {
    setState(() => _loading = true);
    try {
      final res = await http.get(Uri.parse('$BASE_URL/admin/appointments'));
      if (res.statusCode == 200) {
        final body = json.decode(res.body);
        if (body['success'] == true) {
          final list = body['appointments'] as List;
          setState(() {
            _allAppointments = list
                .map((j) => Appointment.fromJson(j as Map<String, dynamic>))
                .toList();
          });
        }
      }
    } catch (_) {}
    setState(() => _loading = false);
  }

  Future<void> _updateStatus(int id, String newStatus, String note) async {
    final payload = {'status': newStatus, 'note': note};
    try {
      final res = await http.put(
        Uri.parse('$BASE_URL/admin/appointments/$id/status'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(payload),
      );
      if (res.statusCode == 200) {
        setState(() {
          final appt = _allAppointments.firstWhere((a) => a.id == id);
          appt.status = newStatus;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Status updated and note logged'))
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update status'))
        );
      }
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Network error'))
      );
    }
  }

  void _showNoteDialog(int apptId, String status) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Add note for $status'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: 'Note',
            hintText: 'Enter notification message',
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final note = controller.text.trim();
              if (note.isNotEmpty) {
                Navigator.pop(context);
                _updateStatus(apptId, status, note);
              }
            },
            child: Text('Submit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filterStatus == 'All'
      ? _allAppointments
      : _allAppointments.where((a) => a.status == _filterStatus).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Appointments'),
        leading: BackButton(),
        actions: [
          DropdownButton<String>(
            value: _filterStatus,
            underline: SizedBox(),
            items: ['All', 'Pending', 'Approved', 'Rejected']
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (v) => setState(() => _filterStatus = v!),
          ),
          SizedBox(width: 16),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchAppointments,
              child: ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (ctx, i) {
                  final appt = filtered[i];
                  return Card(
                    margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      title: Text('${appt.petName} (${appt.service})'),
                      subtitle: Text(
                        '${appt.preferredDate} at ${appt.preferredTime}\nStatus: ${appt.status}'
                      ),
                      isThreeLine: true,
                      trailing: PopupMenuButton<String>(
                        icon: Icon(Icons.more_vert),
                        onSelected: (status) =>
                          _showNoteDialog(appt.id, status),
                        itemBuilder: (_) =>
                          ['Pending', 'Approved', 'Rejected']
                          .map((s) => PopupMenuItem(value: s, child: Text(s)))
                          .toList(),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
