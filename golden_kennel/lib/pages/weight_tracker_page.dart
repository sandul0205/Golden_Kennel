import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WeightRecord {
  final DateTime date;
  final double weight;

  WeightRecord({required this.date, required this.weight});

  factory WeightRecord.fromJson(Map<String, dynamic> json) {
    return WeightRecord(
      date: DateTime.parse(json['visitDate'] as String),
      weight: (json['currentWeight'] is num)
          ? (json['currentWeight'] as num).toDouble()
          : double.tryParse(json['currentWeight'].toString()) ?? 0.0,
    );
  }
}

class WeightTrackerPage extends StatefulWidget {
  const WeightTrackerPage({Key? key}) : super(key: key);

  @override
  State<WeightTrackerPage> createState() => _WeightTrackerPageState();
}

class _WeightTrackerPageState extends State<WeightTrackerPage> {
  List<WeightRecord> weightData = [];
  bool isLoadingWeight = true;
  String? errorWeight;

  @override
  void initState() {
    super.initState();
    fetchWeightData();
  }

  Future<void> fetchWeightData() async {
    final prefs = await SharedPreferences.getInstance();
    final petId = prefs.getInt('petId');
    final token = prefs.getString('token');

    if (petId == null || token == null) {
      setState(() {
        isLoadingWeight = false;
        errorWeight = "Not logged in";
      });
      return;
    }

    try {
      final uri = Uri.parse('http://localhost:3000/vetvisit_data');
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'petId': petId}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final visits = data['visits'] as List<dynamic>;
        setState(() {
          weightData = visits
              .map((e) => WeightRecord.fromJson(e as Map<String, dynamic>))
              .toList();
          isLoadingWeight = false;
        });
      } else {
        setState(() {
          isLoadingWeight = false;
          errorWeight = "Server error: ${response.statusCode}";
        });
      }
    } catch (e) {
      setState(() {
        isLoadingWeight = false;
        errorWeight = "Network error: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = 'Pet Weight Tracker';

    if (isLoadingWeight) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Pet Weight Tracker'),
          backgroundColor: Colors.purple.shade700,
          foregroundColor: Colors.white,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (errorWeight != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Pet Weight Tracker'),
          backgroundColor: Colors.purple.shade700,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Text(
            "Error: $errorWeight",
            style: const TextStyle(color: Colors.red),
          ),
        ),
      );
    }

    if (weightData.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Pet Weight Tracker'),
          backgroundColor: Colors.purple.shade700,
          foregroundColor: Colors.white,
        ),
        body: const Center(child: Text('No weight data available')),
      );
    }

    // Build spots for the chart
    final spots = <FlSpot>[];
    for (int i = 0; i < weightData.length; i++) {
      spots.add(FlSpot(i.toDouble(), weightData[i].weight));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pet Weight Tracker'),
        backgroundColor: Colors.purple.shade700,
        foregroundColor: Colors.white,
        elevation: 4,
        centerTitle: true,
      ),
      backgroundColor: Colors.grey.shade100,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 4,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: true,
                  getDrawingHorizontalLine: (_) =>
                      const FlLine(color: Colors.black12, strokeWidth: 1),
                  getDrawingVerticalLine: (_) =>
                      const FlLine(color: Colors.black12, strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= weightData.length) {
                          return const SizedBox.shrink();
                        }
                        final date = weightData[index].date;
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            '${date.month}/${date.day}',
                            style: const TextStyle(fontSize: 10),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      reservedSize: 40,
                    ),
                  ),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: const Border(
                    bottom: BorderSide(),
                    left: BorderSide(),
                    right: BorderSide(color: Colors.transparent),
                    top: BorderSide(color: Colors.transparent),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: Colors.deepPurple,
                    barWidth: 3,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
                        radius: 4,
                        color: Colors.white,
                        strokeColor: Colors.deepPurple,
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                ],
                minY: spots.map((s) => s.y).reduce((a, b) => a < b ? a : b) - 1,
                maxY: spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) + 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
