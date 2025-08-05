import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:golden_kennel/models/activity_model.dart';
import 'package:golden_kennel/pages/activity_manage.dart';
import 'package:golden_kennel/pages/costManagerPage.dart';
import 'package:golden_kennel/pages/dietPlanViewer.dart';
import 'package:golden_kennel/pages/reminders_page.dart';
import 'package:golden_kennel/pages/weight_tracker_page.dart';
import 'package:golden_kennel/pages/notification.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// HOME PAGE – DASHBOARD
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? petName;
  final DateFormat _headerDateFmt = DateFormat('EEEE, MMMM dd');

  // Activities
  bool isLoadingActivities = true;
  String? errorActivities;
  List<Activity> activities = [];

  // Vaccine
  bool isLoadingVaccine = true;
  String? errorVaccine;
  DateTime? nextVaccineDate;
  DateTime? lastVetVisitDate;

  // Notifications count
  int _unreadCount = 0;

  // Reminders
  bool isLoadingReminders = true;
  String? errorReminders;
  List<Reminder> reminders = [];

  @override
  void initState() {
    super.initState();
    _loadPetName();
    _loadTodayActivities();
    _loadVaccineInfo();
    _fetchUnreadNotificationsCount();
    _loadReminders();
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 18) return 'Good Afternoon';
    return 'Good Evening';
  }

  Future<void> _loadPetName() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('petId');
    final token = prefs.getString('token');
    if (id == null || token == null) return;
    try {
      final res = await http.post(
        Uri.parse('http://localhost:3000/pet_data'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
        body: jsonEncode({'petId': id}),
      );
      if (res.statusCode == 200) {
        final obj = json.decode(res.body) as Map<String, dynamic>;
        setState(() => petName = obj['pet']?['name'] as String?);
      }
    } catch (_) {}
  }

  Future<void> _loadTodayActivities() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('petId');
    final token = prefs.getString('token');
    if (id == null || token == null) {
      setState(() {
        isLoadingActivities = false;
        errorActivities = 'Not logged in';
      });
      return;
    }
    try {
      final res = await http.post(
        Uri.parse('http://localhost:3000/activities_data'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
        body: jsonEncode({'petId': id}),
      );
      if (res.statusCode == 200) {
        final data = json.decode(res.body) as Map<String, dynamic>;
        final raw = data['activities'] as List<dynamic>;
        setState(() {
          activities = raw
              .map((e) => Activity.fromJson(e as Map<String, dynamic>))
              .toList();
          isLoadingActivities = false;
        });
      } else {
        setState(() {
          isLoadingActivities = false;
          errorActivities = 'Server error: ${res.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        isLoadingActivities = false;
        errorActivities = 'Network error: $e';
      });
    }
  }

  Future<void> _loadVaccineInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('petId');
    final token = prefs.getString('token');
    if (id == null || token == null) {
      setState(() {
        isLoadingVaccine = false;
        errorVaccine = 'Not logged in';
      });
      return;
    }
    try {
      final res = await http.post(
        Uri.parse('http://localhost:3000/vetvisit_data'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
        body: jsonEncode({'petId': id}),
      );
      if (res.statusCode == 200) {
        final obj = json.decode(res.body) as Map<String, dynamic>;
        final visits = obj['visits'] as List<dynamic>;
        if (visits.isNotEmpty) {
          final first = visits.first as Map<String, dynamic>;
          setState(() {
            nextVaccineDate = DateTime.tryParse(first['nextVaccineDate'] ?? '');
            lastVetVisitDate = DateTime.tryParse(first['visitDate'] ?? '');
            isLoadingVaccine = false;
          });
        } else {
          setState(() => isLoadingVaccine = false);
        }
      } else {
        setState(() {
          isLoadingVaccine = false;
          errorVaccine = 'Server error: ${res.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        isLoadingVaccine = false;
        errorVaccine = 'Network error: $e';
      });
    }
  }

  Future<void> _fetchUnreadNotificationsCount() async {
    final prefs = await SharedPreferences.getInstance();
    final petId = prefs.getInt('petId');
    final token = prefs.getString('token') ?? '';
    if (petId == null) {
      setState(() => _unreadCount = 0);
      return;
    }
    final url = Uri.parse('http://localhost:3000/pets/$petId/notifications');
    final resp = await http.get(url, headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    });
    if (resp.statusCode == 200) {
      final notes = (json.decode(resp.body)['notifications'] as List<dynamic>);
      setState(() => _unreadCount = notes.where((n) => n['checked'] == 0).length);
    } else {
      setState(() => _unreadCount = 0);
    }
  }

  Future<void> _loadReminders() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('petId');
    final token = prefs.getString('token');
    if (id == null || token == null) {
      setState(() {
        isLoadingReminders = false;
        errorReminders = 'Not logged in';
      });
      return;
    }
    try {
      final res = await http.get(
        Uri.parse('http://localhost:3000/reminders'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200) {
        final data = json.decode(res.body)['reminders'] as List;
        setState(() {
          reminders = data.map((j) => Reminder.fromJson(j)).toList();
          isLoadingReminders = false;
        });
      } else {
        throw Exception('Server error: ${res.statusCode}');
      }
    } catch (e) {
      setState(() {
        isLoadingReminders = false;
        errorReminders = e.toString();
      });
    }
  }

  double _vaccineProgress() {
    if (nextVaccineDate == null || lastVetVisitDate == null) return 0;
    final total = nextVaccineDate!.difference(lastVetVisitDate!).inDays;
    final done = DateTime.now().difference(lastVetVisitDate!).inDays;
    return total <= 0 ? 1 : (done / total).clamp(0.0, 1.0);
  }

  Icon _iconFor(String type) {
    switch (type.toLowerCase()) {
      case 'play':
        return const Icon(Icons.sports_esports, color: Colors.orange);
      case 'exercise':
        return const Icon(Icons.fitness_center, color: Colors.green);
      case 'walk':
        return const Icon(Icons.directions_walk, color: Colors.blue);
      case 'sleep':
        return const Icon(Icons.hotel, color: Colors.indigo);
      default:
        return const Icon(Icons.pets);
    }
  }

  @override
  Widget build(BuildContext context) {
    final headerDate = _headerDateFmt.format(DateTime.now());
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Greeting Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.purple.shade400,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(headerDate,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 14)),
                          const SizedBox(height: 4),
                          Text('${_greeting()}, ${petName ?? 'Guest'}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const NotificationsPage()),
                        ).then((_) => _fetchUnreadNotificationsCount());
                      },
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Icon(Icons.notifications,
                              size: 28, color: Colors.white),
                          if (_unreadCount > 0)
                            Positioned(
                              top: 2,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.redAccent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                constraints: const BoxConstraints(
                                    minWidth: 16, minHeight: 16),
                                child: Text(
                                  '$_unreadCount',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 5),


Card(
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  elevation: 0,
  color: Colors.grey.shade100,
  child: Padding(
    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _customIconButton('assets/reminder.png', 'Reminders', const RemindersPage()),
        _customIconButton('assets/cost.png', 'Costs', const CostManagerPage()),
        _customIconButton('assets/diet.png', 'Diet', const DietPlanViewer()),
        _customIconButton('assets/weight.png', 'Weight', const WeightTrackerPage()),
        _customIconButton('assets/activity.png', 'Activities', const ActivityManagePage()),
      ],
    ),
  ),
),


              const SizedBox(height: 5),

              // Vaccination Tracker
              _vaccineSection(),

              const SizedBox(height: 20),

              // Today's Activity
              _activitySection(),

              const SizedBox(height: 24),

              // Reminders
              _reminderSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _customIconButton(String assetPath, String label, Widget page) {
  return InkWell(
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    ),
    borderRadius: BorderRadius.circular(12),
    child: Column(
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 8,
                offset: Offset(2, 2),
              ),
              BoxShadow(
                color: Colors.white,
                blurRadius: 8,
                offset: Offset(-2, -2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Image.asset(assetPath),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

  Widget _vaccineSection() {
    if (isLoadingVaccine) return const Center(child: CircularProgressIndicator());
    if (errorVaccine != null)
      return Text('Error: $errorVaccine',
          style: const TextStyle(color: Colors.red));
    if (nextVaccineDate == null)
      return const Text('No upcoming vaccination date found');

    final daysLeft = nextVaccineDate!.difference(DateTime.now()).inDays;
    return _sectionContainer(
      title: 'Vaccination Tracker',
      children: [
        Text(
            'Next Vaccination: ${DateFormat('MMM dd, yyyy').format(nextVaccineDate!)}'),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: _vaccineProgress(),
            minHeight: 16,
          ),
        ),
        const SizedBox(height: 10),
        if (daysLeft >= 0)
          Text('Due in $daysLeft day${daysLeft == 1 ? '' : 's'}',
              style: TextStyle(color: daysLeft <= 5 ? Colors.red : Colors.black)),
        if (daysLeft < 0)
          const Text('Overdue! Please contact vet.',
              style: TextStyle(color: Colors.red)),
      ],
    );
  }

  Widget _activitySection() {
    if (isLoadingActivities) return const Center(child: CircularProgressIndicator());
    if (errorActivities != null)
      return Text('Error: $errorActivities',
          style: const TextStyle(color: Colors.red));

    if (activities.isEmpty) {
      // Empty-state chart
      return _sectionContainer(
        title: "Today's Activity Breakdown",
        children: [
          SizedBox(
            height: 140,
            child: PieChart(PieChartData(
              sections: [
                PieChartSectionData(
                  value: 1,
                  color: Colors.grey.shade300,
                  title: 'No Data',
                  radius: 40,
                  titleStyle: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
              centerSpaceRadius: 30,
              sectionsSpace: 0,
            )),
          ),
          const SizedBox(height: 12),
          const Text(
            'No activities logged yet',
            style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    // Non-empty chart
    final Map<String, double> byType = {};
    for (var a in activities) {
      byType.update(a.activityType, (v) => v + a.duration,
          ifAbsent: () => a.duration.toDouble());
    }
    final colors = {
      'play': Colors.orange,
      'exercise': Colors.green,
      'walk': Colors.blue,
      'sleep': Colors.indigo
    };
    final sections = byType.entries.map((e) {
      return PieChartSectionData(
        color: colors[e.key] ?? Colors.grey,
        value: e.value,
        title: '${e.value.toInt()}m',
        radius: 40,
        titleStyle: const TextStyle(
            fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      );
    }).toList();

    return _sectionContainer(
      title: "Today's Activity Breakdown",
      children: [
        SizedBox(
          height: 140,
          child: PieChart(PieChartData(
            sections: sections,
            centerSpaceRadius: 30,
            sectionsSpace: 4,
          )),
        ),
        const SizedBox(height: 12),
        ...activities.map((a) {
          return ListTile(
            dense: true,
            leading: _iconFor(a.activityType),
            subtitle: Text('Duration: ${a.duration}m'),
          );
        }).toList(),
      ],
    );
  }


Widget _reminderSection() {
  if (isLoadingReminders) {
    return const Center(child: CircularProgressIndicator());
  }
  if (errorReminders != null) {
    return Text(
      'Error: $errorReminders',
      style: const TextStyle(color: Colors.red),
    );
  }

  // Build either the “no reminders” message or the list of reminder tiles
  final reminderWidgets = reminders.isEmpty
      ? [
          const Text(
            'No reminders set',
            style: TextStyle(fontStyle: FontStyle.italic),
          )
        ]
      : reminders.map((r) {
          return ListTile(
            // <-- use your image here instead of the alarm icon
            leading: Image.asset(
              'assets/reminder.png',
              width: 32,
              height: 32,
              fit: BoxFit.contain,
            ),
            title: Text(r.reason),
            subtitle: Text('${r.date} at ${r.time}'),
          );
        }).toList();

  return _sectionContainer(
    title: 'Reminders',
    children: [
      
      // then your reminder rows
      ...reminderWidgets,
    ],
  );
}

Widget _sectionContainer({
  required String title,
  required List<Widget> children,
}) =>
    Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, spreadRadius: 1),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
}