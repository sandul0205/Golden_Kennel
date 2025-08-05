// lib/pages/cost_manager_page.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';

class CostManagerPage extends StatefulWidget {
  const CostManagerPage({Key? key}) : super(key: key);

  @override
  State<CostManagerPage> createState() => _CostManagerPageState();
}

class _CostManagerPageState extends State<CostManagerPage> {
  bool _loading = true;
  List<Cost> _costs = [];

  @override
  void initState() {
    super.initState();
    _loadCosts();
  }

  Future<int?> _getPetId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('petId');
  }

  Future<void> _loadCosts() async {
    final petId = await _getPetId();
    if (petId == null) return;

    final resp = await http.get(
      Uri.parse('http://localhost:3000/costs/$petId'),
      headers: {'Content-Type': 'application/json'},
    );
    if (resp.statusCode == 200) {
      final data = json.decode(resp.body);
      setState(() {
        _costs = (data['costs'] as List)
            .map((e) => Cost.fromJson(e))
            .toList();
        _loading = false;
      });
    }
  }

  /// Returns a map day→totalCost for the current month.
  Map<int, double> _currentMonthTotals() {
    final now = DateTime.now();
    final year = now.year, month = now.month;
    // Only costs in this month/year:
    final filtered = _costs.where((c) =>
      c.date.year == year && c.date.month == month
    );
    final m = <int, double>{};
    for (var c in filtered) {
      final day = c.date.day;
      m[day] = (m[day] ?? 0) + c.cost;
    }
    return m;
  }

  /// Helper to get number of days in current month
  int get _daysInMonth {
    final now = DateTime.now();
    final nextMonth = DateTime(now.year, now.month + 1, 1);
    return nextMonth.subtract(const Duration(days: 1)).day;
  }

  // Show dialog for adding or editing a cost
  Future<void> _showEditDialog([Cost? cost]) async {
    final reasonController = TextEditingController(text: cost?.reason ?? '');
    final costController = TextEditingController(text: cost?.cost.toString() ?? '');
    DateTime selectedDate = cost?.date ?? DateTime.now();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(cost == null ? 'Add Cost' : 'Edit Cost'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: reasonController,
                decoration: const InputDecoration(labelText: 'Reason'),
              ),
              TextField(
                controller: costController,
                decoration: const InputDecoration(labelText: 'Cost'),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('Date:'),
                  const SizedBox(width: 8),
                  TextButton(
                    child: Text('${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}'),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() {
                          selectedDate = picked;
                        });
                        Navigator.of(context).pop();
                        _showEditDialog(cost == null
                            ? null
                            : Cost(
                                costId: cost.costId,
                                petId: cost.petId,
                                reason: reasonController.text,
                                cost: double.tryParse(costController.text) ?? 0,
                                date: picked,
                              ));
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          TextButton(
            child: Text(cost == null ? 'Add' : 'Save'),
            onPressed: () async {
              final reason = reasonController.text.trim();
              final costValue = double.tryParse(costController.text) ?? 0;
              if (reason.isEmpty || costValue <= 0) return;
              final petId = await _getPetId();
              if (petId == null) return;
              if (cost == null) {
                // Add new cost
                await http.post(
                  Uri.parse('http://localhost:3000/costs'),
                  headers: {'Content-Type': 'application/json'},
                  body: json.encode({
                    'petId': petId,
                    'reason': reason,
                    'cost': costValue,
                    'date': selectedDate.toIso8601String(),
                  }),
                );
              } else {
                // Edit existing cost
                await http.put(
                  Uri.parse('http://localhost:3000/costs/${cost.costId}'),
                  headers: {'Content-Type': 'application/json'},
                  body: json.encode({
                    'reason': reason,
                    'cost': costValue,
                    'date': selectedDate.toIso8601String(),
                  }),
                );
              }
              Navigator.of(context).pop();
              _loadCosts();
            },
          ),
        ],
      ),
    );
  }

  // Deletes a cost by its ID and reloads the costs list
  Future<void> _deleteCost(int costId) async {
    await http.delete(
      Uri.parse('http://localhost:3000/costs/$costId'),
      headers: {'Content-Type': 'application/json'},
    );
    _loadCosts();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final totals = _currentMonthTotals();
    final days = _daysInMonth;

    // Build one bar per day:
    final barGroups = List.generate(days, (i) {
      final day = i + 1;
      final amt = totals[day] ?? 0.0;
      return BarChartGroupData(
        x: day,
        barRods: [
          BarChartRodData(
            toY: amt,
            width: 12,
            borderRadius: BorderRadius.circular(3),
          )
        ],
      );
    });

    return Scaffold(
      appBar: AppBar(
    title: const Text('Cost Manager'),
    backgroundColor: Colors.purple.shade700,
    foregroundColor: Colors.white,
    elevation: 4,
    centerTitle: true,
  ),
  backgroundColor: Colors.grey.shade100,
  floatingActionButton: FloatingActionButton(
    backgroundColor: Colors.purple,
    foregroundColor: Colors.white,
    elevation: 6,
    child: const Icon(Icons.add),
    onPressed: () => _showEditDialog(),
  ),
      body: Column(
        children: [
          // ----- Current Month Chart -----
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Expenses for ${DateFormat('MMMM yyyy').format(DateTime.now())}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceBetween,
                barGroups: barGroups,
                gridData: FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 5,
                      getTitlesWidget: (value, meta) {
                        // show label every 5 days to avoid clutter
                        if (value % 5 != 0) return const SizedBox.shrink();
                        return Text(value.toInt().toString());
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: true, interval: 50),
                  ),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ----- List of costs -----
          Expanded(
            child: ListView.builder(
              itemCount: _costs.length,
              itemBuilder: (_, i) {
                final c = _costs[i];
                return ListTile(
                  title: Text(c.reason),
                  subtitle: Text(
                    '\Rs.${c.cost.toStringAsFixed(2)} – '
                    '${DateFormat('MMM dd, yyyy').format(c.date)}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _showEditDialog(c),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _deleteCost(c.costId),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class Cost {
  final int costId;
  final int petId;
  final String reason;
  final double cost;
  final DateTime date;

  Cost({
    required this.costId,
    required this.petId,
    required this.reason,
    required this.cost,
    required this.date,
  });

  factory Cost.fromJson(Map<String, dynamic> json) => Cost(
        costId: json['costId'] as int,
        petId: json['petId'] as int,
        reason: json['reason'] as String,
        cost: (json['cost'] as num).toDouble(),
        date: DateTime.parse(json['date'] as String),
      );
}
