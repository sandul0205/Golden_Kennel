// lib/pages/appointments_page.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timeline_tile/timeline_tile.dart';

import '../models/appointment_model.dart';
import '../models/vet_visit_model.dart';
import 'add_appointment_page.dart';

class AppointmentsPage extends StatefulWidget {
  const AppointmentsPage({super.key});
  @override
  State<AppointmentsPage> createState() => _AppointmentsPageState();
}

class _AppointmentsPageState extends State<AppointmentsPage> {
  List<AppointmentModel> _appointments = [];
  List<VetVisit> _vetVisits = [];
  bool _loadingAppts = true, _loadingHistory = true;
  String? _errorAppts, _errorHistory;

  /// Which date the user has selected in the week-strip.
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _fetchAppointments();
    _fetchVetVisits();
  }

  Future<void> _fetchAppointments() async {
    setState(() {
      _loadingAppts = true;
      _errorAppts = null;
    });
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) {
      setState(() {
        _errorAppts = 'Login required.';
        _loadingAppts = false;
      });
      return;
    }

    final res = await http.get(
      Uri.parse('http://localhost:3000/appointments'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      if (data['success'] == true) {
        final raw = data['appointments'] as List<dynamic>;
        _appointments = raw
            .map((e) => AppointmentModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        _errorAppts = 'Failed to load.';
      }
    } else {
      _errorAppts = 'Error ${res.statusCode}';
    }
    setState(() {
      _loadingAppts = false;
    });
  }

  Future<void> _fetchVetVisits() async {
    setState(() {
      _loadingHistory = true;
      _errorHistory = null;
    });
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final petId = prefs.getInt('petId');
    if (token == null || petId == null) {
      setState(() {
        _errorHistory = 'Login required.';
        _loadingHistory = false;
      });
      return;
    }

    final res = await http.post(
      Uri.parse('http://localhost:3000/vetvisit_data'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      },
      body: json.encode({'petId': petId}),
    );
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      if (data['success'] == true) {
        final raw = data['visits'] as List<dynamic>;
        _vetVisits = raw
            .map((e) => VetVisit.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        _errorHistory = 'Failed to load history.';
      }
    } else {
      _errorHistory = 'Error ${res.statusCode}';
    }
    setState(() {
      _loadingHistory = false;
    });
  }

  String _fmt(DateTime dt) =>
      DateFormat('MMM dd, yyyy • hh:mm a').format(dt);

  Future<void> _reschedule(AppointmentModel appt) async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: appt.date.isAfter(now) ? appt.date : now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (pickedDate == null) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
          hour: appt.date.hour, minute: appt.date.minute),
    );
    if (pickedTime == null) return;

    final newDt = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Login required to reschedule.')),
      );
      return;
    }

    final res = await http.post(
      Uri.parse('http://localhost:3000/update_appointment'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'appointmentId': appt.appointmentId,
        'newDate': newDt.toIso8601String(),
      }),
    );
    final body = json.decode(res.body) as Map<String, dynamic>;
    if (res.statusCode == 200 && body['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appointment rescheduled.')),
      );
      await _fetchAppointments();
      await _fetchVetVisits();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(body['message'] ?? 'Reschedule failed.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Compute start of this week (Monday)
    final startOfWeek = _selectedDate
        .subtract(Duration(days: _selectedDate.weekday - 1));

    return Scaffold(
      appBar: AppBar(
    title: const Text('Appointments'),
    backgroundColor: Colors.purple.shade700,
    foregroundColor: Colors.white,
    elevation: 4,
    centerTitle: true,
  ),
  backgroundColor: Colors.grey.shade100,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // — Date Header
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text(
                DateFormat('MMMM d, yyyy').format(_selectedDate),
                style: const TextStyle(
                    fontSize: 26, fontWeight: FontWeight.bold),
              ),
            ),

            // — Weekday Selector
            SizedBox(
              height: 60,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 7,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemBuilder: (ctx, idx) {
                  final day = startOfWeek.add(Duration(days: idx));
                  final isSelected = day.year == _selectedDate.year &&
                      day.month == _selectedDate.month &&
                      day.day == _selectedDate.day;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedDate = day;
                      });
                    },
                    child: Container(
                      width: 56,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: isSelected
                          ? BoxDecoration(
                              color: Colors.purple,
                              borderRadius: BorderRadius.circular(8),
                            )
                          : null,
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            DateFormat('E').format(day),
                            style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.black54),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${day.day}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? Colors.white
                                  : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // — Appointments Timeline
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'My Appointments',
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),

            if (_loadingAppts)
              const Center(child: CircularProgressIndicator())
            else if (_errorAppts != null)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16),
                child: Text(_errorAppts!,
                    style: const TextStyle(color: Colors.red)),
              )
            else if (_appointments.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('No appointments scheduled.'),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _appointments.length,
                itemBuilder: (ctx, i) {
                  final appt = _appointments[i];
                  final timeLabel =
                      DateFormat('hh:mm a').format(appt.date);
                  final isFirst = i == 0;
                  final isLast =
                      i == _appointments.length - 1;

                  return TimelineTile(
                    alignment: TimelineAlign.manual,
                    lineXY: 0.1,
                    isFirst: isFirst,
                    isLast: isLast,
                    indicatorStyle: IndicatorStyle(
                      width: 20,
                      height: 20,
                      color: Colors.purple,
                    ),
                    beforeLineStyle: LineStyle(
                        color: Colors.purple, thickness: 2),
                    afterLineStyle: LineStyle(
                        color: Colors.grey.shade300,
                        thickness: 2),
                    startChild: Container(
                      alignment: Alignment.centerRight,
                      padding:
                          const EdgeInsets.only(right: 8),
                      child: Text(
                        timeLabel,
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600),
                      ),
                    ),
                    endChild: Padding(
                      padding: const EdgeInsets.only(
                          left: 8, bottom: 16),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                        color: i == 0
                            ? Colors.purple.shade50
                            : Colors.white,
                        child: ListTile(
                          contentPadding:
                              const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                          leading: CircleAvatar(
                            backgroundColor:
                                Colors.orange.shade100,
                            child: const Icon(Icons.event,
                                color: Colors.orange),
                          ),
                          title: Text(appt.service,
                              style: TextStyle(
                                fontWeight:
                                    FontWeight.bold,
                                color: i == 0
                                    ? Colors.purple
                                    : Colors.black,
                              )),
                          subtitle: Text(_fmt(appt.date)),
                          trailing: IconButton(
                            icon: Icon(Icons.edit,
                                color: i == 0
                                    ? Colors.purple
                                    : Colors.grey),
                            onPressed: () =>
                                _reschedule(appt),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),

            const SizedBox(height: 24),

            // — Medical History (unchanged)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Medical History',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
            ),
            if (_loadingHistory)
              const Center(child: CircularProgressIndicator())
            else if (_errorHistory != null)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16),
                child: Text(_errorHistory!,
                    style: const TextStyle(color: Colors.red)),
              )
            else if (_vetVisits.isEmpty)
              const Padding(
                padding:
                    EdgeInsets.symmetric(horizontal: 16),
                child: Text('No medical history found.'),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics:
                    const NeverScrollableScrollPhysics(),
                itemCount: _vetVisits.length,
                itemBuilder: (ctx, i) {
                  final v = _vetVisits[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    child: Card(
                      shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(12)),
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              DateFormat(
                                      'MMM dd, yyyy  •  hh:mm a')
                                  .format(v.visitDate),
                              style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight:
                                      FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                    Icons.description,
                                    size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                    child: Text(
                                        'Reason: ${v.visitedReason}')),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                    Icons.monitor_weight,
                                    size: 20),
                                const SizedBox(width: 8),
                                Text(
                                    'Weight: ${v.currentWeight.toStringAsFixed(1)} kg'),
                              ],
                            ),
                            if (v.nextVisitDate != null) ...[
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(
                                      Icons.calendar_today,
                                      size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Next Visit: ${DateFormat('MMM dd, yyyy  •  hh:mm a').format(v.nextVisitDate!)}'
                                      '${v.nextVisitReason != null ? ' — ${v.nextVisitReason}' : ''}',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            if (v.nextVaccineDate != null) ...[
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.vaccines,
                                      size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Next Vaccine: ${DateFormat('MMM dd, yyyy  •  hh:mm a').format(v.nextVaccineDate!)}'
                                      '${v.nextVaccineName != null ? ' — ${v.nextVaccineName}' : ''}',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

            const SizedBox(height: 32),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final added = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
                builder: (_) => const AddAppointmentPage()),
          );
          if (added == true) {
            _fetchAppointments();
            _fetchVetVisits();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
