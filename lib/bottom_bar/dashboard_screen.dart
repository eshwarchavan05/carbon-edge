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
  late Timer _timer;
  final Random _random = Random();
  double _xValue = 0;
  String _selectedMachine = "Kiln A";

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
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isWide = constraints.maxWidth > 1200;

        if (isWide) {
          return Row(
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
                      _buildMainChart(),
                      const SizedBox(height: 24),
                      const PlantHeatmap(isMobile: false),
                    ],
                  ),
                ),
              ),
              const DashboardRightPanel(),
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
                _buildMainChart(),
                const SizedBox(height: 24),
                const PlantHeatmap(isMobile: true),
                const SizedBox(height: 24),
                const DashboardRightPanel(isMobile: true), // Reusing right panel content for mobile bottom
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
          style: TextStyle(
            fontSize: 14,
            color: AppTheme.textSecondary,
          ),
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
          const Text(
            "View:",
            style: TextStyle(color: AppTheme.textSecondary),
          ),
          DropdownButton<String>(
            value: _selectedMachine,
            dropdownColor: AppTheme.surface,
            underline: const SizedBox(),
            style: const TextStyle(
                color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
            icon: const Icon(Icons.keyboard_arrow_down,
                color: AppTheme.textSecondary),
            items: ["Kiln A", "Kiln B", "Kiln C"]
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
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
    // Using a Wrap or Grid based on width
    return LayoutBuilder(builder: (context, constraints) {
      double width = constraints.maxWidth;
      int count = width > 800 ? 5 : 2;
      // Decreased aspect ratio to give more vertical space to cards
      double ratio = width > 800 ? 1.2 : 1.5;

      return GridView.count(
        crossAxisCount: count,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: ratio,
        children: const [
          KPICard(
            title: "Kiln Temperature",
            value: "1,250",
            unit: "°C",
            trend: "↗",
            isPositiveTrend: false, // High temp might be bad/drift
            accentColor: AppTheme.neonOrange,
            icon: Icons.thermostat,
          ),
          KPICard(
            title: "Motor Vibration",
            value: "0.85",
            unit: "mm/s",
            trend: "↓",
            isPositiveTrend: true,
            accentColor: AppTheme.neonCyan,
            icon: Icons.vibration,
          ),
          KPICard(
            title: "Airflow Rate",
            value: "18,500",
            unit: "m³/s",
            trend: "↗",
            isPositiveTrend: true,
            accentColor: AppTheme.neonCyan,
            icon: Icons.air,
          ),
          KPICard(
            title: "Power Consumption",
            value: "4,500",
            unit: "kW",
            trend: "↓",
            isPositiveTrend: true,
            accentColor: AppTheme.neonOrange,
            icon: Icons.electric_bolt,
          ),
          KPICard(
            title: "Fuel Usage",
            value: "320",
            unit: "L/hr",
            trend: "↗",
            isPositiveTrend: false,
            accentColor: AppTheme.neonRed,
            icon: Icons.local_gas_station,
          ),
        ],
      );
    });
  }

  Widget _buildMainChart() {
    return NeonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildChartTab("Temperature", true),
                _buildChartTab("Vibration", false),
                _buildChartTab("Pressure", false),
                _buildChartTab("Load", false),
                _buildChartTab("Airflow", false),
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
                  // Adding a third line for "Pressure" or similar to match image complexity
                  LineChartBarData(
                    spots: _energySpots
                        .map((e) => FlSpot(e.x, e.y * 0.8 + 10))
                        .toList(),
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

  Widget _buildChartTab(String label, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isSelected
            ? AppTheme.surfaceLight
            : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? AppTheme.textSecondary : Colors.transparent,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? AppTheme.textPrimary : AppTheme.textSecondary,
          fontSize: 12,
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
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: AppTheme.textSecondary)),
      ],
    );
  }
}
