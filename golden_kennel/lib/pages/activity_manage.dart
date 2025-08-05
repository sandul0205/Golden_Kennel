// lib/pages/activity_manage_page.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:golden_kennel/models/activity_model.dart';
import 'package:golden_kennel/pages/add_activity_page.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ActivityManagePage extends StatefulWidget {
  const ActivityManagePage({super.key});

  @override
  State<ActivityManagePage> createState() => _ActivityManagePageState();
}

class _ActivityManagePageState extends State<ActivityManagePage> {
  bool isLoading = true;
  String? errorMsg;
  List<Activity> activities = [];

  @override
  void initState() {
    super.initState();
    _fetchMonthlyActivities();
  }

  Future<void> _fetchMonthlyActivities() async {
    setState(() {
      isLoading = true;
      errorMsg = null;
    });
    final prefs = await SharedPreferences.getInstance();
    final petId = prefs.getInt('petId');
    final token = prefs.getString('token');
    if (petId == null || token == null) {
      setState(() {
        isLoading = false;
        errorMsg = 'Please log in to view activities';
      });
      return;
    }

    try {
      final res = await http.post(
        Uri.parse('http://localhost:3000/activities_data2'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'petId': petId, 'scope': 'month'}),
      );
      if (res.statusCode == 200) {
        final data = json.decode(res.body) as Map<String, dynamic>;
        final raw = data['activities'] as List<dynamic>;
        setState(() {
          activities = raw
              .map((e) => Activity.fromJson(e as Map<String, dynamic>))
              .toList();
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
          errorMsg = 'Server error: ${res.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMsg = 'Network error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Activities'),
        elevation: 0,
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const AddActivityPage()),
          );
          if (result == true) _fetchMonthlyActivities();
        },
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Banner Image
            SizedBox(
              height: 150,
              width: double.infinity,
              child: Image.asset(
                'assets/pet_activity.jpg',
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 16),
            // Main Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : (errorMsg != null)
                        ? Center(
                            child: Card(
                              color: Colors.red[50],
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Text(
                                  errorMsg!,
                                  style: const TextStyle(color: Colors.redAccent, fontSize: 16),
                                ),
                              ),
                            ),
                          )
                        : (filteredActivities.isEmpty)
                            ? const Center(child: Text('No activities for this month', style: TextStyle(fontSize: 16)))
                            : ListView.separated(
                                itemCount: _groupedData().length,
                                separatorBuilder: (_, __) => const SizedBox(height: 16),
                                itemBuilder: (ctx, i) {
                                  final entry = _groupedData().entries.elementAt(i);
                                  return _chartCard(entry.key, entry.value);
                                },
                              ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Filter activities to current month
  List<Activity> get filteredActivities {
    final now = DateTime.now();
    return activities.where((a) => a.date.year == now.year && a.date.month == now.month).toList();
  }

  // Group filtered activities by type and day
  Map<String, Map<int, double>> _groupedData() {
    final grouped = <String, Map<int, double>>{};
    for (final a in filteredActivities) {
      grouped.putIfAbsent(a.activityType, () => {});
      grouped[a.activityType]!.update(
        a.date.day,
        (v) => v + a.duration.toDouble(),
        ifAbsent: () => a.duration.toDouble(),
      );
    }
    return grouped;
  }

  Widget _chartCard(String type, Map<int, double> perDay) {
    final entries = perDay.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
    final barGroups = entries
        .map((e) => BarChartGroupData(
              x: e.key,
              barRods: [
                BarChartRodData(fromY: 0, toY: e.value, width: 12, borderRadius: BorderRadius.circular(4), color: _colorFor(type)),
              ],
            ))
        .toList();
    final title = '${type[0].toUpperCase()}${type.substring(1)} – minutes per day';
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            SizedBox(
              height: 200,
              child: BarChart(
              BarChartData(
                  barGroups: barGroups,
                  alignment: BarChartAlignment.spaceAround,
                  gridData: FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, interval: 5, getTitlesWidget: (v, _) => Text(v.toInt().toString(), style: const TextStyle(fontSize: 10)))),
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _colorFor(String type) {
    switch (type.toLowerCase()) {
      case 'play': return Colors.orange;
      case 'exercise': return Colors.green;
      case 'walk': return Colors.blue;
      case 'sleep': return Colors.indigo;
      default: return Colors.grey;
    }
  }
}