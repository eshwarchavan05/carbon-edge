import 'dart:async';
import 'dart:math';

import 'package:carbonedge/theme/app_theme.dart';
import 'package:carbonedge/widgets/kpi_card.dart';
import 'package:carbonedge/widgets/neon_card.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<FlSpot> _energySpots = [];
  List<FlSpot> _fuelSpots = [];
  late Timer _timer;
  final Random _random = Random();
  double _xValue = 0;

  @override
  void initState() {
    super.initState();
    _generateInitialData();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateData();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _generateInitialData() {
    for (int i = 0; i < 30; i++) {
      double energy = 40 + sin(i * 0.2) * 10 + _random.nextDouble() * 5;
      double fuel = 30 + cos(i * 0.2) * 8 + _random.nextDouble() * 4;
      _energySpots.add(FlSpot(i.toDouble(), energy));
      _fuelSpots.add(FlSpot(i.toDouble(), fuel));
      _xValue = i.toDouble();
    }
  }

  void _updateData() {
    setState(() {
      _xValue += 1;
      double energy = 40 + sin(_xValue * 0.2) * 10 + _random.nextDouble() * 5;
      double fuel = 30 + cos(_xValue * 0.2) * 8 + _random.nextDouble() * 4;
      _energySpots.add(FlSpot(_xValue, energy));
      _fuelSpots.add(FlSpot(_xValue, fuel));
      if (_energySpots.length > 30) {
        _energySpots.removeAt(0);
        _fuelSpots.removeAt(0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // KPI Cards Row
          LayoutBuilder(
            builder: (context, constraints) {
              int crossAxisCount = constraints.maxWidth > 1200
                  ? 4
                  : constraints.maxWidth > 800
                      ? 2
                      : 1;
              double childAspectRatio = constraints.maxWidth > 1200
                  ? 1.5
                  : constraints.maxWidth > 800
                      ? 1.8
                      : 2.2;

              return GridView.count(
                crossAxisCount: crossAxisCount,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: childAspectRatio,
                children: const [
                  KPICard(
                    title: "Energy Saved This Month",
                    value: "45,890",
                    unit: "kWh",
                    trend: "+12.5% vs last month",
                    isPositiveTrend: true,
                    icon: Icons.bolt,
                    accentColor: AppTheme.neonCyan,
                  ),
                  KPICard(
                    title: "CO₂ Reduced",
                    value: "314",
                    unit: "tons/month",
                    trend: "On track",
                    isPositiveTrend: true,
                    icon: Icons.cloud_outlined,
                    accentColor: AppTheme.neonGreen,
                  ),
                  KPICard(
                    title: "Cost Savings",
                    value: "₹7.8L",
                    unit: "",
                    trend: "Above target",
                    isPositiveTrend: true,
                    icon: Icons.currency_rupee,
                    accentColor: AppTheme.neonOrange,
                  ),
                  KPICard(
                    title: "AI Actions Implemented",
                    value: "15 / 88%",
                    unit: "Impact",
                    trend: "High adoption",
                    isPositiveTrend: true,
                    icon: Icons.psychology,
                    accentColor: AppTheme.neonRed,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // Analytics Row
          LayoutBuilder(
            builder: (context, constraints) {
              bool isWide = constraints.maxWidth > 900;
              return Flex(
                direction: isWide ? Axis.horizontal : Axis.vertical,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Energy & Fuel Analytics Chart
                  Expanded(
                    flex: isWide ? 3 : 0,
                    child: NeonCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Energy & Fuel Analytics",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 300,
                            child: LineChart(
                              LineChartData(
                                gridData: FlGridData(
                                  show: true,
                                  drawVerticalLine: true,
                                  getDrawingHorizontalLine: (value) => FlLine(
                                    color: AppTheme.surfaceLight.withValues(alpha: 0.5),
                                    strokeWidth: 1,
                                  ),
                                  getDrawingVerticalLine: (value) => FlLine(
                                    color: AppTheme.surfaceLight.withValues(alpha: 0.5),
                                    strokeWidth: 1,
                                  ),
                                ),
                                titlesData: FlTitlesData(
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 40,
                                      getTitlesWidget: (value, meta) {
                                        return Text(
                                          value.toInt().toString(),
                                          style: const TextStyle(
                                            color: AppTheme.textSecondary,
                                            fontSize: 10,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  bottomTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                ),
                                borderData: FlBorderData(
                                  show: true,
                                  border: Border.all(
                                    color: AppTheme.surfaceLight,
                                    width: 1,
                                  ),
                                ),
                                lineBarsData: [
                                  LineChartBarData(
                                    spots: _energySpots,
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
                                    spots: _fuelSpots,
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
                                minY: 0,
                                maxY: 60,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (isWide)
                    const SizedBox(width: 24)
                  else
                    const SizedBox(height: 24),
                  // CO2 & ESG Analytics
                  Expanded(
                    flex: isWide ? 2 : 0,
                    child: NeonCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "CO₂ & ESG Analytics",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Center(
                            child: CircularPercentIndicator(
                              radius: 80.0,
                              lineWidth: 12.0,
                              percent: 0.88,
                              center: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "88/100",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 24.0,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    "ESG Score",
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              circularStrokeCap: CircularStrokeCap.round,
                              backgroundColor: AppTheme.surfaceLight,
                              progressColor: AppTheme.neonGreen,
                              animation: true,
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _ESGStat(
                                label: "Scope 1",
                                value: "55%",
                                color: AppTheme.neonGreen,
                              ),
                              _ESGStat(
                                label: "Scope 2",
                                value: "30%",
                                color: AppTheme.neonCyan,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ESGStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ESGStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(Icons.shield_outlined, color: color),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: AppTheme.textPrimary,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}
