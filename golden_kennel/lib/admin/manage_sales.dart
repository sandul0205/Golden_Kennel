import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';  // ensure fl_chart:^0.60.0 in pubspec.yaml

// ─ Models ─────────────────────────────────────────────────────
class Sale {
  final int    saleId, petId, productId, quantity;
  final double cost;
  final String date, petName, productName;

  Sale({
    required this.saleId,
    required this.petId,
    required this.productId,
    required this.quantity,
    required this.cost,
    required this.date,
    required this.petName,
    required this.productName,
  });

  factory Sale.fromJson(Map<String, dynamic> j) => Sale(
        saleId:      j['saleId'],
        petId:       j['petId'],
        petName:     j['petName'],
        productId:   j['productId'],
        productName: j['productName'],
        quantity:    j['quantity'],
        cost:        (j['cost'] as num).toDouble(),
        date:        j['date'],
      );
}

class SalesSummary {
  final double revenue;
  final int    quantity;
  SalesSummary({required this.revenue, required this.quantity});
  factory SalesSummary.fromJson(Map<String, dynamic> j) => SalesSummary(
        revenue:  (j['overall']['revenue'] as num).toDouble(),
        quantity: j['overall']['quantity'] as int,
      );
}

class DailyData {
  final DateTime day;
  final double   totalRevenue;
  final int      totalQuantity;
  DailyData({
    required this.day,
    required this.totalRevenue,
    required this.totalQuantity,
  });
  factory DailyData.fromJson(Map<String, dynamic> j) => DailyData(
        day:           DateTime.parse(j['day']),
        totalRevenue:  (j['totalRevenue'] as num).toDouble(),
        totalQuantity: j['totalQuantity'] as int,
      );
}

// ─ Service ────────────────────────────────────────────────────
class DataService {
  static const _base = 'http://localhost:3000';

  static Future<List<Sale>> fetchSales(String start, String end) async {
    final uri = Uri.parse('$_base/admin/sales')
        .replace(queryParameters: {'startDate': start, 'endDate': end});
    final r = await http.get(uri);
    if (r.statusCode == 200) {
      final list = jsonDecode(r.body)['sales'] as List;
      return list.map((e) => Sale.fromJson(e)).toList();
    }
    throw Exception('fetchSales ${r.statusCode}');
  }

  static Future<Map<String, dynamic>> fetchSummary(String start, String end) async {
    final r = await http.post(
      Uri.parse('$_base/admin/sales/summary'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'startDate': start, 'endDate': end}),
    );
    if (r.statusCode == 200) return jsonDecode(r.body);
    throw Exception('fetchSummary ${r.statusCode}');
  }
}

// ─ UI ─────────────────────────────────────────────────────────
class ManageSalesPage extends StatefulWidget {
  @override
  _ManageSalesPageState createState() => _ManageSalesPageState();
}

class _ManageSalesPageState extends State<ManageSalesPage> {
  DateTime? _start, _end;
  bool      _loading = false;
  String?   _error;

  SalesSummary?   _summary;
  List<DailyData> _daily = [];
  List<Sale>      _sales = [];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _start = DateTime(now.year, now.month, 1);
    _end   = DateTime(now.year, now.month + 1, 0);
    _loadAll();
  }

  Future _pickDate(bool isStart) async {
    final now = DateTime.now();
    final dt = await showDatePicker(
      context: context,
      initialDate: isStart ? _start! : _end!,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (dt != null) {
      setState(() {
        if (isStart) _start = dt;
        else         _end   = dt;
      });
    }
  }

  Future _loadAll() async {
    if (_start == null || _end == null) return;
    final s = _start!.toIso8601String().split('T').first;
    final e = _end!  .toIso8601String().split('T').first;

    setState(() { _loading = true; _error = null; });
    try {
      final summaryMap = await DataService.fetchSummary(s, e);
      final salesList  = await DataService.fetchSales(s, e);

      setState(() {
        _summary = SalesSummary.fromJson(summaryMap);
        _daily   = (summaryMap['daily'] as List)
            .map((j) => DailyData.fromJson(j)).toList();
        _sales   = salesList;
      });
    } catch (ex) {
      setState(() => _error = ex.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
      appBar: AppBar(title: Text('Sales Analysis')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          // ── date pickers + load
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _pickDate(true),
                child: Text(_start == null
                    ? 'Start'
                    : _start!.toIso8601String().split('T').first),
              ),
            ),
            SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: () => _pickDate(false),
                child: Text(_end == null
                    ? 'End'
                    : _end!.toIso8601String().split('T').first),
              ),
            ),
            SizedBox(width: 8),
            ElevatedButton(onPressed: _loadAll, child: Text('Load')),
          ]),
          SizedBox(height: 16),

          // ── loading / error
          if (_loading)
            Center(child: CircularProgressIndicator())
          else if (_error != null)
            Text('Error: $_error',
                style: TextStyle(color: Colors.red))
          else ...[
            // ── summary
            if (_summary != null)
              Card(
                margin: EdgeInsets.only(bottom: 16),
                child: ListTile(
                  title: Text(
                    'Revenue: \$${_summary!.revenue.toStringAsFixed(2)}'),
                  subtitle: Text('Units sold: ${_summary!.quantity}'),
                ),
              ),

            // ── daily revenue chart
            if (_daily.isNotEmpty)
              SizedBox(
                height: 200,
                child: LineChart(
                  LineChartData(
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (v, meta) {
                            final i = v.toInt();
                            if (i < 0 || i >= _daily.length)
                              return SizedBox.shrink();
                            final d = _daily[i].day;
                            return Text('${d.month}/${d.day}',
                                style: TextStyle(fontSize: 10));
                          },
                        ),
                      ),
                      leftTitles:
                          AxisTitles(sideTitles: SideTitles(showTitles: true)),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: List.generate(
                          _daily.length,
                          (i) => FlSpot(
                            i.toDouble(),
                            _daily[i].totalRevenue,
                          ),
                        ),
                        isCurved: true,
                      )
                    ],
                  ),
                ),
              ),

            SizedBox(height: 16),
            Text('Sales Details',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),

            // ── sales list
            Expanded(
              child: ListView.builder(
                itemCount: _sales.length,
                itemBuilder: (_, i) {
                  final s = _sales[i];
                  return ListTile(
                    leading: Icon(Icons.attach_money),
                    title: Text(
                      'Sale #${s.saleId}: ${s.petName} → ${s.productName}'),
                    subtitle: Text(
                      'Qty: ${s.quantity}  •  \$${s.cost.toStringAsFixed(2)}\n'
                      'Date: ${s.date}',
                    ),
                    isThreeLine: true,
                  );
                },
              ),
            ),
          ],
        ]),
      ),
    );
  }
}
