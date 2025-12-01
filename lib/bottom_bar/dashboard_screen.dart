import 'dart:async';
import 'dart:math';

import 'package:carbonedge/theme/app_theme.dart';
import 'package:carbonedge/widgets/dashboard_right_panel.dart';
import 'package:carbonedge/widgets/kpi_card.dart';
import 'package:carbonedge/widgets/neon_card.dart';
import 'package:carbonedge/widgets/plant_explorer.dart';
import 'package:carbonedge/widgets/plant_heatmap.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<FlSpot> _energySpots = [];
  List<FlSpot> _fuelSpots = [];
  List<FlSpot> _pressureSpots = [];
  late Timer _timer;
  final Random _random = Random();
  double _xValue = 0;
  String _selectedMachine = "Kiln A";
  String _selectedChartTab = "Temperature";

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
      double pressure = 25 + sin(i * 0.15) * 6 + _random.nextDouble() * 3;
      _energySpots.add(FlSpot(i.toDouble(), energy));
      _fuelSpots.add(FlSpot(i.toDouble(), fuel));
      _pressureSpots.add(FlSpot(i.toDouble(), pressure));
      _xValue = i.toDouble();
    }
  }

  void _updateData() {
    setState(() {
      _xValue += 1;
      double energy = 40 + sin(_xValue * 0.2) * 10 + _random.nextDouble() * 5;
      double fuel = 30 + cos(_xValue * 0.2) * 8 + _random.nextDouble() * 4;
      double pressure = 25 + sin(_xValue * 0.15) * 6 + _random.nextDouble() * 3;
      _energySpots.add(FlSpot(_xValue, energy));
      _fuelSpots.add(FlSpot(_xValue, fuel));
      _pressureSpots.add(FlSpot(_xValue, pressure));
      if (_energySpots.length > 30) {
        _energySpots.removeAt(0);
        _fuelSpots.removeAt(0);
        _pressureSpots.removeAt(0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isWide = constraints.maxWidth > 1200;

        if (isWide) {
          return Stack(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PlantExplorer(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeader(),
                          const SizedBox(height: 24),
                          _buildKPIs(isWide),
                          const SizedBox(height: 24),
                          _buildMainChart(isWide: true),
                          const SizedBox(height: 24),
                          _buildSecondaryCharts(),
                          const SizedBox(height: 24),
                          const PlantHeatmap(isMobile: false),
                        ],
                      ),
                    ),
                  ),
                  const DashboardRightPanel(),
                ],
              ),
            ],
          );
        } else {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildMobileHeader(),
                const SizedBox(height: 24),
                _buildKPIs(isWide),
                const SizedBox(height: 24),
                _buildMainChart(isWide: false),
                const SizedBox(height: 24),
                _buildSecondaryCharts(),
                const SizedBox(height: 24),
                const PlantHeatmap(isMobile: true),
                const SizedBox(height: 24),
                const DashboardRightPanel(isMobile: true),
              ],
            ),
          );
        }
      },
    );
  }

  Widget _buildHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Plant Dashboard – Live Overview",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        SizedBox(height: 8),
        Text(
          "Real-time metrics from SCADA and IIoT sensors.",
          style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
        ),
      ],
    );
  }

  Widget _buildMobileHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text("View:", style: TextStyle(color: AppTheme.textSecondary)),
          DropdownButton<String>(
            value: _selectedMachine,
            dropdownColor: AppTheme.surface,
            underline: const SizedBox(),
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
            ),
            icon: const Icon(
              Icons.keyboard_arrow_down,
              color: AppTheme.textSecondary,
            ),
            items: [
              "Kiln A",
              "Kiln B",
              "Kiln C",
            ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (val) {
              setState(() {
                _selectedMachine = val!;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildKPIs(bool isWide) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double width = constraints.maxWidth;
        int count = width > 800 ? 5 : 2;
        double ratio = width > 800 ? 1.2 : 1.5;

        return GridView.count(
          crossAxisCount: count,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: ratio,
          children: [
            KPICard(
              title: "Kiln Temperature",
              value: "1,250",
              unit: "°C",
              trend: "↗",
              isPositiveTrend: false,
              accentColor: AppTheme.neonOrange,
              icon: Icons.thermostat,
              isWeb: isWide,
            ),
            KPICard(
              title: "Motor Vibration",
              value: "0.85",
              unit: "mm/s",
              trend: "↓",
              isPositiveTrend: true,
              accentColor: AppTheme.neonCyan,
              icon: Icons.vibration,
              isWeb: isWide,
            ),
            KPICard(
              title: "Airflow Rate",
              value: "18,500",
              unit: "m³/s",
              trend: "↗",
              isPositiveTrend: true,
              accentColor: AppTheme.neonCyan,
              icon: Icons.air,
              isWeb: isWide,
            ),
            KPICard(
              title: "Power Consumption",
              value: "4,500",
              unit: "kW",
              trend: "↓",
              isPositiveTrend: true,
              accentColor: AppTheme.neonOrange,
              icon: Icons.electric_bolt,
              isWeb: isWide,
            ),
            KPICard(
              title: "Fuel Usage",
              value: "320",
              unit: "L/hr",
              trend: "↗",
              isPositiveTrend: false,
              accentColor: AppTheme.neonRed,
              icon: Icons.local_gas_station,
              isWeb: isWide,
            ),
          ],
        );
      },
    );
  }

  Widget _buildMainChart({bool isWide = false}) {
    return NeonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildChartTab(
                  "Temperature",
                  _selectedChartTab == "Temperature",
                  isWide: isWide,
                ),
                _buildChartTab(
                  "Vibration",
                  _selectedChartTab == "Vibration",
                  isWide: isWide,
                ),
                _buildChartTab(
                  "Pressure",
                  _selectedChartTab == "Pressure",
                  isWide: isWide,
                ),
                _buildChartTab(
                  "Load",
                  _selectedChartTab == "Load",
                  isWide: isWide,
                ),
                _buildChartTab(
                  "Airflow",
                  _selectedChartTab == "Airflow",
                  isWide: isWide,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 300,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: AppTheme.surfaceLight.withValues(alpha: 0.3),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: _energySpots,
                    isCurved: true,
                    color: AppTheme.neonOrange,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppTheme.neonOrange.withValues(alpha: 0.1),
                    ),
                  ),
                  LineChartBarData(
                    spots: _fuelSpots,
                    isCurved: true,
                    color: AppTheme.neonCyan,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppTheme.neonCyan.withValues(alpha: 0.1),
                    ),
                  ),
                  LineChartBarData(
                    spots: _pressureSpots,
                    isCurved: true,
                    color: AppTheme.neonGreen,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendItem(label: "Temperature", color: AppTheme.neonOrange),
              SizedBox(width: 16),
              _LegendItem(label: "Vibration", color: AppTheme.neonCyan),
              SizedBox(width: 16),
              _LegendItem(label: "Pressure", color: AppTheme.neonGreen),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSecondaryCharts() {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isWide = constraints.maxWidth > 800;

        if (isWide) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _buildRadarChart()),
                const SizedBox(width: 16),
                Expanded(child: _buildBarChart()),
                const SizedBox(width: 16),
                Expanded(child: _buildPieChart()),
              ],
            ),
          );
        } else {
          return Column(
            children: [
              _buildRadarChart(),
              const SizedBox(height: 16),
              _buildBarChart(),
              const SizedBox(height: 16),
              _buildPieChart(),
            ],
          );
        }
      },
    );
  }

  Widget _buildRadarChart() {
    return NeonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Equipment Health Score",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Multi-dimensional analysis",
            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 250,
            child: RadarChart(
              RadarChartData(
                radarShape: RadarShape.polygon,
                radarBorderData: BorderSide(
                  color: AppTheme.surfaceLight.withValues(alpha: 0.3),
                  width: 2,
                ),
                gridBorderData: BorderSide(
                  color: AppTheme.surfaceLight.withValues(alpha: 0.3),
                  width: 1,
                ),
                tickBorderData: const BorderSide(color: Colors.transparent),
                tickCount: 5,
                ticksTextStyle: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 10,
                ),
                radarBackgroundColor: Colors.transparent,
                dataSets: [
                  RadarDataSet(
                    fillColor: AppTheme.neonCyan.withValues(alpha: 0.2),
                    borderColor: AppTheme.neonCyan,
                    borderWidth: 3,
                    dataEntries: [
                      const RadarEntry(value: 85),
                      const RadarEntry(value: 92),
                      const RadarEntry(value: 78),
                      const RadarEntry(value: 88),
                      const RadarEntry(value: 95),
                      const RadarEntry(value: 82),
                    ],
                  ),
                ],
                getTitle: (index, angle) {
                  const titles = [
                    'Temp',
                    'Vibration',
                    'Pressure',
                    'Flow',
                    'Power',
                    'Efficiency',
                  ];
                  return RadarChartTitle(text: titles[index], angle: angle);
                },
                titleTextStyle: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart() {
    return NeonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Hourly Production Rate",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Last 6 hours comparison",
            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 250,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 120,
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const hours = [
                          '14:00',
                          '15:00',
                          '16:00',
                          '17:00',
                          '18:00',
                          '19:00',
                        ];
                        if (value.toInt() >= 0 &&
                            value.toInt() < hours.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              hours[value.toInt()],
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 10,
                              ),
                            ),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: AppTheme.surfaceLight.withValues(alpha: 0.3),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: [
                  _buildBarGroup(0, 95, AppTheme.neonOrange),
                  _buildBarGroup(1, 88, AppTheme.neonCyan),
                  _buildBarGroup(2, 102, AppTheme.neonGreen),
                  _buildBarGroup(3, 78, AppTheme.neonOrange),
                  _buildBarGroup(4, 110, AppTheme.neonCyan),
                  _buildBarGroup(5, 92, AppTheme.neonGreen),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  BarChartGroupData _buildBarGroup(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 16,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(4),
            topRight: Radius.circular(4),
          ),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: 120,
            color: AppTheme.surfaceLight.withValues(alpha: 0.2),
          ),
        ),
      ],
    );
  }

  Widget _buildPieChart() {
    return NeonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Energy Distribution",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Current consumption breakdown",
            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 250,
            child: Stack(
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 60,
                    sections: [
                      PieChartSectionData(
                        value: 35,
                        title: '35%',
                        color: AppTheme.neonOrange,
                        radius: 50,
                        titleStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      PieChartSectionData(
                        value: 28,
                        title: '28%',
                        color: AppTheme.neonCyan,
                        radius: 50,
                        titleStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      PieChartSectionData(
                        value: 22,
                        title: '22%',
                        color: AppTheme.neonGreen,
                        radius: 50,
                        titleStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      PieChartSectionData(
                        value: 15,
                        title: '15%',
                        color: AppTheme.neonRed,
                        radius: 50,
                        titleStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        '4,500',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        'kW Total',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppTheme.textSecondary.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Wrap(
            spacing: 16,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _LegendItem(label: "Kiln", color: AppTheme.neonOrange),
              _LegendItem(label: "Motors", color: AppTheme.neonCyan),
              _LegendItem(label: "HVAC", color: AppTheme.neonGreen),
              _LegendItem(label: "Other", color: AppTheme.neonRed),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChartTab(String label, bool isSelected, {bool isWide = false}) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedChartTab = label;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.surfaceLight : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppTheme.textSecondary : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppTheme.textPrimary : AppTheme.textSecondary,
            fontSize: isWide ? 14 : 12,
            fontWeight: isWide && isSelected
                ? FontWeight.bold
                : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final String label;
  final Color color;

  const _LegendItem({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
        ),
      ],
    );
  }
}
