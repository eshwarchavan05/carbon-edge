import 'dart:async';
import 'dart:math';
import 'package:carbonedge/theme/app_theme.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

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

      // Introduce multiple layers of slow variation to create a long, non-repeating cycle
      // Very slow drift (period ~1000 units)
      double verySlowVar = sin(phase * 0.01);
      // Medium slow variation (period ~200 units)
      double slowVar = sin(phase * 0.05 + x * 0.01);

      switch (tabIndex) {
        case 0: // Temperature - complex drift
          y =
              185 +
              5 * sin(x * 0.2 + phase) +
              3 * verySlowVar + // Long term drift
              2 * sin(x * 0.05 + phase * 0.3) + // Secondary wave
              (_random.nextDouble() - 0.5) * 1.5;
          break;
        case 1: // Vibration - chaotic spikes
          y =
              2.5 +
              sin(x * 5 + phase * 6) * 1.0 +
              (_random.nextDouble() - 0.5) * 1.5;
          // Spikes depend on a complex interaction of phases
          if (_random.nextDouble() > (0.92 + verySlowVar * 0.05)) {
            y += 2.0 + _random.nextDouble() * 3.0;
          }
          break;
        case 2: // Pressure - varying pulse width and amplitude
          y =
              11.0 +
              sin(x * 1.0 + phase) * (0.8 + slowVar * 0.3) +
              (_random.nextDouble() - 0.5) * 0.3;
          // Pulses occur based on a slower beat
          if (sin(x * 0.2 + phase * 0.05) > (0.8 + verySlowVar * 0.1)) {
            y += 1.5 + slowVar * 0.5;
          }
          break;
        case 3: // Airflow - irregular drops
          y =
              4200 +
              sin(x * 0.5 + phase) * 150 +
              verySlowVar * 100 + // Baseline shifts slowly
              (_random.nextDouble() - 0.5) * 50;
          // Drops are less predictable
          if ((x + phase * 1.5) % (15 + slowVar * 5) < 2) {
            y -= 400 + _random.nextDouble() * 200;
          }
          break;
        case 4: // Power Load - varying load steps
          // Step changes happen at varying intervals
          double stepPeriod = 20 + slowVar * 10;
          double step = ((x + phase) % stepPeriod > stepPeriod / 2) ? 50 : 0;
          y =
              300 +
              step +
              sin(x * 3 + phase * 5) * 10 +
              (_random.nextDouble() - 0.5) * 5 +
              verySlowVar * 30; // Load baseline varies significantly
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
      case 0:
        return Colors.red.shade600; // Temperature = Red
      case 1:
        return Colors.orange.shade700; // Vibration = Orange
      case 2:
        return Colors.blue.shade700; // Pressure = Blue
      case 3:
        return Colors.green.shade600; // Airflow = Green
      case 4:
        return Colors.purple.shade600; // Power = Purple
      default:
        return Colors.grey;
    }
  }

  String _getUnit(int tab) {
    switch (tab) {
      case 0:
        return "°C";
      case 1:
        return "mm/s";
      case 2:
        return "bar";
      case 3:
        return "m³/h";
      case 4:
        return "kW";
      default:
        return "";
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWide = constraints.maxWidth > 900;

        if (isWide) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Metrics
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        "Efficiency",
                        "92%",
                        "+1.4%",
                        Icons.trending_up,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildMetricCard(
                        "Energy",
                        "420 kWh",
                        "-2.1%",
                        Icons.flash_on,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildMetricCard(
                        "Output",
                        "1,250",
                        "Units",
                        Icons.production_quantity_limits,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Main Area: Chart
                _buildCenterPanel(),
                const SizedBox(height: 24),
                // Event Log
                _buildEventLogPanel(),
              ],
            ),
          );
        } else {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildMetricCard(
                  "Efficiency",
                  "92%",
                  "+1.4%",
                  Icons.trending_up,
                ),
                const SizedBox(height: 16),
                _buildMetricCard("Energy", "420 kWh", "-2.1%", Icons.flash_on),
                const SizedBox(height: 16),
                _buildMetricCard(
                  "Output",
                  "1,250",
                  "Units",
                  Icons.production_quantity_limits,
                ),
                const SizedBox(height: 24),
                _buildCenterPanel(),
                const SizedBox(height: 24),
                _buildEventLogPanel(),
              ],
            ),
          );
        }
      },
    );
  }

  Widget _buildMetricCard(
    String title,
    String value,
    String subValue,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.surfaceLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
              Icon(icon, color: AppTheme.neonCyan),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subValue,
            style: TextStyle(
              color: subValue.startsWith('+')
                  ? AppTheme.neonGreen
                  : AppTheme.neonRed,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventLogPanel() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.surfaceLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            time,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              event,
              style: const TextStyle(color: AppTheme.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCenterPanel() {
    final int tab = _tabController.index;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.surfaceLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  "Machine Overview – Kiln A",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.settings, color: AppTheme.textSecondary),
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 20),
          TabBar(
            controller: _tabController,
            labelColor: _getLineColor(tab),
            unselectedLabelColor: AppTheme.textSecondary,
            indicatorColor: _getLineColor(tab),
            dividerColor: Colors.transparent,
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
            height: 400,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: true,
                  horizontalInterval: _getGridInterval(tab),
                  getDrawingHorizontalLine: (v) => FlLine(
                    color: AppTheme.surfaceLight.withValues(alpha: 0.5),
                    strokeWidth: 1,
                  ),
                  getDrawingVerticalLine: (v) => FlLine(
                    color: AppTheme.surfaceLight.withValues(alpha: 0.5),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 50,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          "${value.toStringAsFixed(tab == 1 || tab == 2 ? 1 : 0)} ${_getUnit(tab)}",
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border.all(color: AppTheme.surfaceLight),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: _dataSets[tab],
                    isCurved: tab == 0 || tab == 4,
                    curveSmoothness: 0.35,
                    color: _getLineColor(tab),
                    barWidth: tab == 1 ? 1.5 : 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(show: tab == 1),
                    dashArray: tab == 2 ? [8, 4] : null,
                    belowBarData: BarAreaData(
                      show: true,
                      color: _getLineColor(
                        tab,
                      ).withValues(alpha: tab == 3 ? 0.15 : 0.1),
                    ),
                  ),
                ],
                minY: _getMinY(tab),
                maxY: _getMaxY(tab),
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _getGridInterval(int tab) {
    switch (tab) {
      case 0:
        return 5; // 5°C
      case 1:
        return 1; // 1 mm/s
      case 2:
        return 1; // 1 bar
      case 3:
        return 200; // 200 m³/h
      case 4:
        return 25; // 25 kW
      default:
        return 10;
    }
  }

  double _getMinY(int tab) => [170.0, 0.0, 8.0, 3500.0, 250.0][tab];
  double _getMaxY(int tab) => [200.0, 7.0, 14.0, 4900.0, 420.0][tab];
}
