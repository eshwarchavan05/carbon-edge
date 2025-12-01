import 'dart:async';
import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class MachinesScreen extends StatefulWidget {
  const MachinesScreen({super.key});

  @override
  State<MachinesScreen> createState() => _MachinesScreenState();
}

class _MachinesScreenState extends State<MachinesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Timer _timer;

  final List<List<FlSpot>> _dataSets = List.generate(5, (_) => []);
  double _phase = 0.0;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _generateAllInitialData();
    _timer = Timer.periodic(const Duration(milliseconds: 120), (_) {
      _updateAllWaveforms();
    });
  }

  void _generateAllInitialData() {
    for (int i = 0; i < 5; i++) {
      _dataSets[i] = _generateWaveform(i, 0.0);
    }
  }

  void _updateAllWaveforms() {
    setState(() {
      _phase += 0.07;
      for (int i = 0; i < 5; i++) {
        _dataSets[i] = _generateWaveform(i, _phase);
      }
    });
  }

  List<FlSpot> _generateWaveform(int tabIndex, double phase) {
    final spots = <FlSpot>[];
    for (double x = 0; x < 40; x += 0.5) {
      double y = 0.0;

      switch (tabIndex) {
        case 0: // Temperature - slow drift + oscillation
          y = 185 + 5 * sin(x * 0.2 + phase) + (_random.nextDouble() - 0.5) * 2.0;
          break;
        case 1: // Vibration - noisy with spikes
          y = 2.5 +
              sin(x * 5 + phase * 6) * 1.0 +
              (_random.nextDouble() - 0.5) * 1.5;
          if (_random.nextDouble() > 0.9) y += 2.0; // Occasional spike
          break;
        case 2: // Pressure - pulses every ~10s
          y = 11.0 +
              sin(x * 1.0 + phase) * 0.8 +
              (_random.nextDouble() - 0.5) * 0.3;
          if (sin(x * 0.2) > 0.8) y += 1.5;
          break;
        case 3: // Airflow - drops every 12s
          y = 4200 +
              sin(x * 0.5 + phase) * 150 +
              (_random.nextDouble() - 0.5) * 50;
          if (x % 15 < 2) y -= 400;
          break;
        case 4: // Power Load - step changes + ripple
          double step = (x % 20 > 10) ? 50 : 0;
          y = 300 + step + sin(x * 3 + phase * 5) * 10 + (_random.nextDouble() - 0.5) * 5;
          break;
      }
      
      // Clamp values to prevent out of bounds
      double min = _getMinY(tabIndex);
      double max = _getMaxY(tabIndex);
      y = y.clamp(min + (max - min) * 0.05, max - (max - min) * 0.05);
      
      spots.add(FlSpot(x, y));
    }
    return spots;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _timer.cancel();
    super.dispose();
  }

  // Unique styling per tab
  Color _getLineColor(int tab) {
    switch (tab) {
      case 0: return Colors.red.shade600;        // Temperature = Red
      case 1: return Colors.orange.shade700;     // Vibration = Orange
      case 2: return Colors.blue.shade700;        // Pressure = Blue
      case 3: return Colors.green.shade600;      // Airflow = Green
      case 4: return Colors.purple.shade600;     // Power = Purple
      default: return Colors.grey;
    }
  }

  String _getUnit(int tab) {
    switch (tab) {
      case 0: return "°C";
      case 1: return "mm/s";
      case 2: return "bar";
      case 3: return "m³/h";
      case 4: return "kW";
      default: return "";
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWide = constraints.maxWidth > 1200;

        return isWide
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 300, child: _buildLeftPanel()),
                    const SizedBox(width: 24),
                    Expanded(flex: 3, child: _buildCenterPanel()),
                    const SizedBox(width: 24),
                    SizedBox(width: 300, child: _buildRightPanel()),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildLeftPanel(),
                    const SizedBox(height: 24),
                    _buildCenterPanel(),
                    const SizedBox(height: 24),
                    _buildRightPanel(),
                  ],
                ),
              );
      },
    );
  }

  Widget _buildLeftPanel() {
    return Column(
      children: [
        _buildMetricCard("Efficiency", "92%", "+1.4%", Icons.trending_up),
        const SizedBox(height: 16),
        _buildMetricCard("Energy", "420 kWh", "-2.1%", Icons.flash_on),
        const SizedBox(height: 16),
        _buildMetricCard("Output", "1,250", "Units", Icons.production_quantity_limits),
      ],
    );
  }

  Widget _buildMetricCard(String title, String value, String subValue, IconData icon) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(color: Colors.grey)),
                Icon(icon, color: Colors.blue),
              ],
            ),
            const SizedBox(height: 12),
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(subValue, style: TextStyle(color: subValue.startsWith('+') ? Colors.green : Colors.red)),
          ],
        ),
      ),
    );
  }

  Widget _buildRightPanel() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("AI Insights", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            const Text("• Optimization recommended for Fan 3"),
            const SizedBox(height: 8),
            const Text("• Predicted maintenance in 48h"),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {},
              child: const Text("View Report"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventLogItem(String time, String event) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Text(time, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(width: 16),
          Expanded(child: Text(event)),
        ],
      ),
    );
  }

  Widget _buildCenterPanel() {
    final int tab = _tabController.index;

    return Card(
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    "Machine Overview – Kiln A",
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(icon: const Icon(Icons.settings), onPressed: () {}),
              ],
            ),
            const SizedBox(height: 20),
            TabBar(
              controller: _tabController,
              labelColor: _getLineColor(tab),
              unselectedLabelColor: Colors.grey,
              indicatorColor: _getLineColor(tab),
              tabs: const [
                Tab(text: "Temperature"),
                Tab(text: "Vibration"),
                Tab(text: "Pressure"),
                Tab(text: "Airflow"),
                Tab(text: "Power Load"),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 320,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: true,
                    horizontalInterval: _getGridInterval(tab),
                    getDrawingHorizontalLine: (v) => FlLine(color: Colors.grey.shade300, strokeWidth: 1),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 50,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            "${value.toStringAsFixed(tab == 1 || tab == 2 ? 1 : 0)} ${_getUnit(tab)}",
                            style: TextStyle(color: _getLineColor(tab), fontSize: 11, fontWeight: FontWeight.w600),
                          );
                        },
                      ),
                    ),
                    bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: true, border: Border.all(color: Colors.grey.shade300)),
                  lineBarsData: [
                    LineChartBarData(
                      spots: _dataSets[tab],
                      isCurved: tab == 0 || tab == 4, // Smooth for temp & power
                      curveSmoothness: 0.35,
                      color: _getLineColor(tab),
                      barWidth: tab == 1 ? 1.5 : 3, // Thinner for noisy vibration
                      isStrokeCapRound: true,
                      dotData: FlDotData(show: tab == 1), // Dots only on vibration spikes
                      dashArray: tab == 2 ? [8, 4] : null, // Dashed line for pressure
                      belowBarData: BarAreaData(
                        show: true,
                        color: _getLineColor(tab).withOpacity(tab == 3 ? 0.15 : 0.1),
                      ),
                    ),
                  ],
                  minY: _getMinY(tab),
                  maxY: _getMaxY(tab),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text("Event Log", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),
            _buildEventLogItem("08:21", "Temperature drift exceeded baseline"),
            _buildEventLogItem("08:23", "AI detected imbalance on Fan 3"),
          ],
        ),
      ),
    );
  }

  double _getGridInterval(int tab) {
    switch (tab) {
      case 0: return 5;    // 5°C
      case 1: return 1;    // 1 mm/s
      case 2: return 1;    // 1 bar
      case 3: return 200;  // 200 m³/h
      case 4: return 25;   // 25 kW
      default: return 10;
    }
  }

  double _getMinY(int tab) => [170.0, 0.0, 8.0, 3500.0, 250.0][tab];
  double _getMaxY(int tab) => [200.0, 7.0, 14.0, 4900.0, 420.0][tab];
}