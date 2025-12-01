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

  // One dataset per tab
  final List<List<FlSpot>> _dataSets = List.generate(5, (_) => []);
  double _phase = 0.0;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _generateAllInitialData();

    // Update every 100ms for smooth but not overkill animation
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      _updateAllWaveforms();
    });
  }

  void _generateAllInitialData() {
    for (int tab = 0; tab < 5; tab++) {
      _dataSets[tab] = _generateWaveform(tab, 0.0);
    }
  }

  void _updateAllWaveforms() {
    setState(() {
      _phase += 0.08;
      for (int tab = 0; tab < 5; tab++) {
        _dataSets[tab] = _generateWaveform(tab, _phase);
      }
    });
  }

  List<FlSpot> _generateWaveform(int tabIndex, double phase) {
    final List<FlSpot> spots = [];
    final double t = phase;

    for (double x = 0; x < 40; x += 0.5) {
      double y = 0.0;

      switch (tabIndex) {
        case 0: // Temperature - slow upward trend + small oscillation
          y = 180 + 8 * sin(x * 0.3 + t) + 0.02 * x + (_random.nextDouble() - 0.5) * 1.5;
          break;

        case 1: // Vibration - high frequency noise + occasional spikes
          y = 1.2 +
              sin(x * 2.0 + t * 3) * 0.8 +
              sin(x * 8.0) * 0.3 +
              (x ~/ 8 % 5 == 0 ? _random.nextDouble() * 3 : 0) +
              (_random.nextDouble() - 0.5) * 0.4;
          break;

        case 2: // Pressure - stable with periodic pulses
          y = 10.5 +
              sin(x * 0.8 + t) * 0.8 +
              (sin(x * 0.2) > 0.7 ? 2.0 : 0.0) +
              (_random.nextDouble() - 0.5) * 0.2;
          break;

        case 3: // Airflow - mostly flat with occasional drops
          y = 4200 +
              sin(x * 0.4 + t * 0.7) * 120 +
              (x ~/ 12 % 7 == 0 ? -600 + _random.nextDouble() * 200 : 0) +
              (_random.nextDouble() - 0.5) * 50;
          break;

        case 4: // Power Load - step-like behavior with ripple
          double base = 280 + 40 * sin(x * 0.15);
          y = base +
              sin(x * 3.0 + t * 5) * 8 +
              (_random.nextDouble() - 0.5) * 10;
          break;
      }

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

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWide = constraints.maxWidth > 1200;

        if (isWide) {
          return Padding(
            padding: const EdgeInsets.all(24.0),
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
          );
        } else {
          return SingleChildScrollView(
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
        }
      },
    );
  }

  Widget _buildLeftPanel() {
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                const Text("Machine Health",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                CircularPercentIndicator(
                  radius: 70.0,
                  lineWidth: 10.0,
                  percent: 0.75,
                  center: const Text("75%",
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                  progressColor: Colors.orange,
                  backgroundColor: Colors.orange.withOpacity(0.2),
                ),
                const SizedBox(height: 8),
                const Text("Drift Detected", style: TextStyle(color: Colors.orange)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildMetricCard("Pressure", "316", "Mean: 10.88", Icons.speed),
        const SizedBox(height: 8),
        _buildMetricCard("Vibration", "2.69", "Peak: 3.1", Icons.vibration),
        const SizedBox(height: 8),
        _buildMetricCard("Energy", "2.91 kWh", "", Icons.bolt),
      ],
    );
  }

  Widget _buildMetricCard(String title, String value, String subValue, IconData icon) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Colors.grey[700]),
        title: Text(title),
        subtitle: Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        trailing: subValue.isEmpty ? null : Text(subValue, style: TextStyle(color: Colors.grey[600])),
      ),
    );
  }

  Widget _buildCenterPanel() {
    final int currentTab = _tabController.index;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Machine Overview – Kiln A",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                IconButton(icon: const Icon(Icons.settings), onPressed: () {}),
              ],
            ),
            const SizedBox(height: 20),
            TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: "Temperature"),
                Tab(text: "Vibration"),
                Tab(text: "Pressure"),
                Tab(text: "Airflow"),
                Tab(text: "Power Load"),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 300,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 50,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                    bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: _dataSets[currentTab],
                      isCurved: true,
                      color: Colors.blue,
                      barWidth: 2,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.blue.withOpacity(0.1),
                      ),
                    ),
                  ],
                  minY: _getMinY(currentTab),
                  maxY: _getMaxY(currentTab),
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

  double _getMinY(int tab) {
    switch (tab) {
      case 0: return 170;   // Temperature
      case 1: return 0;     // Vibration
      case 2: return 8;      // Pressure
      case 3: return 3500;   // Airflow
      case 4: return 200;    // Power Load
      default: return 0;
    }
  }

  double _getMaxY(int tab) {
    switch (tab) {
      case 0: return 200;   // Temperature
      case 1: return 6;     // Vibration
      case 2: return 14;    // Pressure
      case 3: return 4800;  // Airflow
      case 4: return 400;   // Power Load
      default: return 100;
    }
  }

  Widget _buildEventLogItem(String time, String event) {
    return ListTile(
      dense: true,
      title: Text(event),
      leading: Text(time, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildRightPanel() {
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("AI Insights & Anomalies",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                const ListTile(
                  dense: true,
                  leading: Icon(Icons.warning, color: Colors.red),
                  title: Text("6°C upward temperature drift detected"),
                ),
                const ListTile(
                  dense: true,
                  leading: Icon(Icons.info, color: Colors.orange),
                  title: Text("Cause: Secondary fan imbalance"),
                ),
                const ListTile(
                  dense: true,
                  leading: Icon(Icons.info, color: Colors.orange),
                  title: Text("Pattern repeating every 45 mins"),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Recommendations",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.arrow_downward),
                  title: const Text("Lower fuel feed slightly"),
                  onTap: () {},
                ),
                ListTile(
                  leading: const Icon(Icons.build),
                  title: const Text("Inspect secondary fan bearings"),
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}