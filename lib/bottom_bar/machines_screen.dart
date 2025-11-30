import 'dart:async';
import 'dart:math';

import 'package:carbonedge/theme/app_theme.dart';
import 'package:carbonedge/widgets/neon_card.dart';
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
  final List<FlSpot> _waveSpots1 = [];
  final List<FlSpot> _waveSpots2 = [];
  double _phase = 0.0;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _generateInitialData();
    _timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      _updateWaveform();
    });
  }

  void _generateInitialData() {
    for (double i = 0; i < 40; i += 0.5) {
      _waveSpots1.add(FlSpot(i, sin(i) + _random.nextDouble() * 0.2));
      _waveSpots2.add(FlSpot(i, cos(i) * 0.5 + _random.nextDouble() * 0.2));
    }
  }

  void _updateWaveform() {
    setState(() {
      _phase += 0.1;
      _waveSpots1.clear();
      _waveSpots2.clear();
      for (double i = 0; i < 40; i += 0.5) {
        // More complex waveform simulation
        double y1 = sin(i + _phase) * 2 +
            sin((i + _phase) * 2.5) * 0.5 +
            (_random.nextDouble() - 0.5) * 0.4;
        double y2 = cos(i + _phase * 1.2) * 1.5 +
            sin((i + _phase) * 0.8) * 0.8 +
            (_random.nextDouble() - 0.5) * 0.3;

        _waveSpots1.add(FlSpot(i, y1));
        _waveSpots2.add(FlSpot(i, y2));
      }
    });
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
        bool isWide = constraints.maxWidth > 1200;

        if (isWide) {
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 300,
                  child: _buildLeftPanel(),
                ),
                const SizedBox(width: 24),
                Expanded(
                  flex: 3,
                  child: _buildCenterPanel(),
                ),
                const SizedBox(width: 24),
                SizedBox(
                  width: 300,
                  child: _buildRightPanel(),
                ),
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
        NeonCard(
          child: Column(
            children: [
              const Text(
                "Machine Health",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 24),
              CircularPercentIndicator(
                radius: 80.0,
                lineWidth: 12.0,
                percent: 0.75,
                center: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "75%",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 32.0,
                        color: AppTheme.neonOrange,
                      ),
                    ),
                    Text(
                      "Drift Detected",
                      style: TextStyle(
                        fontSize: 12.0,
                        color: AppTheme.neonOrange,
                      ),
                    ),
                  ],
                ),
                circularStrokeCap: CircularStrokeCap.round,
                backgroundColor: AppTheme.surfaceLight,
                progressColor: AppTheme.neonOrange,
                animation: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildMetricCard("Pressure", "316", "Mean: 10.88", Icons.speed),
        const SizedBox(height: 8),
        _buildMetricCard("Vibration", "2.69", "Peak: 3.1", Icons.vibration),
        const SizedBox(height: 8),
        _buildMetricCard("Energy", "2.91", "kWh", Icons.bolt),
      ],
    );
  }

  Widget _buildMetricCard(
      String title, String value, String subValue, IconData icon) {
    return NeonCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.textSecondary),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: AppTheme.textSecondary)),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(subValue, style: const TextStyle(color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildCenterPanel() {
    return NeonCard(
      borderColor: AppTheme.neonOrange,
      glow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  "Machine Overview – Kiln A",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(Icons.settings, color: AppTheme.textSecondary),
            ],
          ),
          const SizedBox(height: 24),
          TabBar(
            controller: _tabController,
            isScrollable: true,
            indicatorColor: AppTheme.neonOrange,
            labelColor: AppTheme.neonOrange,
            unselectedLabelColor: AppTheme.textSecondary,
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
            height: 300,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: true,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: AppTheme.surfaceLight.withValues(alpha: 0.3),
                    strokeWidth: 1,
                  ),
                  getDrawingVerticalLine: (value) => FlLine(
                    color: AppTheme.surfaceLight.withValues(alpha: 0.3),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toStringAsFixed(1),
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: _waveSpots1,
                    isCurved: true,
                    color: AppTheme.neonCyan,
                    barWidth: 2,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppTheme.neonCyan.withValues(alpha: 0.1),
                    ),
                  ),
                  LineChartBarData(
                    spots: _waveSpots2,
                    isCurved: true,
                    color: AppTheme.neonOrange,
                    barWidth: 2,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppTheme.neonOrange.withValues(alpha: 0.1),
                    ),
                  ),
                ],
                minY: -4,
                maxY: 4,
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            "Event Log",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _buildEventLogItem("08:21", "Temperature drift exceeded baseline"),
          _buildEventLogItem("08:23", "AI detected imbalance on Fan 3"),
        ],
      ),
    );
  }

  Widget _buildEventLogItem(String time, String event) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(time,
              style: const TextStyle(
                  color: AppTheme.neonCyan, fontWeight: FontWeight.bold)),
          const SizedBox(width: 16),
          Expanded(child: Text(event, style: const TextStyle(color: AppTheme.textPrimary))),
        ],
      ),
    );
  }

  Widget _buildRightPanel() {
    return Column(
      children: [
        NeonCard(
          borderColor: AppTheme.neonRed,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "AI Insights & Anomalies",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              _buildInsightItem(
                  "6°C upward temperature drift detected", AppTheme.neonRed),
              const SizedBox(height: 8),
              _buildInsightItem(
                  "Cause: Secondary fan imbalance", AppTheme.neonOrange),
              const SizedBox(height: 8),
              _buildInsightItem(
                  "Pattern repeating every 45 mins", AppTheme.neonOrange),
            ],
          ),
        ),
        const SizedBox(height: 16),
        NeonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Recommendations Shortcut",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.arrow_back, size: 16),
                label: const Expanded(child: Text("Lower fuel feed slightly", overflow: TextOverflow.ellipsis)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.textPrimary,
                  alignment: Alignment.centerLeft,
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.arrow_forward, size: 16),
                label: const Expanded(child: Text("Inspect secondary fan bearings", overflow: TextOverflow.ellipsis)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.textPrimary,
                  alignment: Alignment.centerLeft,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInsightItem(String text, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        text,
        style: const TextStyle(color: AppTheme.textPrimary, fontSize: 12),
      ),
    );
  }
}
