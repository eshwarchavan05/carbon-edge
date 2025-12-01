import 'package:carbonedge/data/machine_data.dart';
import 'package:carbonedge/theme/app_theme.dart';
import 'package:carbonedge/widgets/neon_card.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  int _selectedAlertIndex = 0;

  final List<Map<String, dynamic>> _alerts = [
    {
      "title": "Temperature Drift Detected",
      "description": "Upward drift of +6°C over last 14 minutes.",
      "machine": MachineData.machines[0],
      "time": "08:22:45",
      "severity": "Critical",
      "rootCause": "Secondary fan imbalance",
      "action": "Reduce secondary airflow by 4% for 12 minutes",
    },
    {
      "title": "AI Anomaly Detected",
      "description": "AI identified secondary airflow imbalance.",
      "machine": "Motor 7",
      "time": "08:20:10",
      "severity": "High",
      "rootCause": "Bearing wear detected",
      "action": "Schedule maintenance check",
    },
    {
      "title": "Pressure Fluctuation",
      "description": "Erratic pressure readings.",
      "machine": "Pump B",
      "time": "08:21:55",
      "severity": "Medium",
      "rootCause": "Valve sticking",
      "action": "Cycle valve manually",
    },
    {
      "title": "Minor Vibration",
      "description": "Low-level harmonic imbalance.",
      "machine": "Fan 3",
      "time": "08:19:30",
      "severity": "Low",
      "rootCause": "Loose mounting bolt",
      "action": "Tighten during next shift",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isWide = constraints.maxWidth > 1000;

        if (isWide) {
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Panel: Filters
                SizedBox(
                  width: 250,
                  child: _buildFiltersPanel(),
                ),
                const SizedBox(width: 24),
                // Center Panel: Alert List
                Expanded(
                  flex: 3,
                  child: ListView.separated(
                    itemCount: _alerts.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      return _buildAlertCard(index, true);
                    },
                  ),
                ),
                const SizedBox(width: 24),
                // Right Panel: Details
                Expanded(
                  flex: 3,
                  child: _buildDetailPanel(_alerts[_selectedAlertIndex]),
                ),
              ],
            ),
          );
        } else {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildFiltersPanel(),
              const SizedBox(height: 16),
              ...List.generate(_alerts.length, (index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: _buildAlertCard(index, false),
                );
              }),
            ],
          );
        }
      },
    );
  }

  Widget _buildFiltersPanel() {
    return NeonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Alert Filter Controls",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildFilterChip("Critical", AppTheme.neonRed),
              _buildFilterChip("High", AppTheme.neonOrange),
              _buildFilterChip(
                  "Medium", AppTheme.neonOrange.withValues(alpha: 0.7)),
              _buildFilterChip("Low", AppTheme.neonCyan),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            "Sensor Type Filters",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          _buildSwitchFilter("Kilns", true),
          _buildSwitchFilter("Furnaces", false),
          _buildSwitchFilter("Vibration", true),
          _buildSwitchFilter("Pressure", false),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style:
            TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildSwitchFilter(String label, bool value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textPrimary)),
          Switch(
            value: value,
            onChanged: (val) {},
            activeTrackColor: AppTheme.neonOrange.withValues(alpha: 0.3),
            activeColor: AppTheme.neonOrange,
          ),
        ],
      ),
    );
  }

  Widget _buildAlertCard(int index, bool isWide) {
    final alert = _alerts[index];
    final isSelected = index == _selectedAlertIndex && isWide;
    Color severityColor;
    switch (alert["severity"]) {
      case "Critical":
        severityColor = AppTheme.neonRed;
        break;
      case "High":
        severityColor = AppTheme.neonOrange;
        break;
      case "Medium":
        severityColor = Colors.yellow;
        break;
      default:
        severityColor = AppTheme.neonCyan;
    }

    return GestureDetector(
      onTap: () {
        if (isWide) {
          setState(() {
            _selectedAlertIndex = index;
          });
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => Scaffold(
                appBar: AppBar(
                  title: const Text("Alert Details"),
                  backgroundColor: AppTheme.background,
                ),
                body: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: _buildDetailPanel(alert),
                ),
              ),
            ),
          );
        }
      },
      child: NeonCard(
        borderColor: isSelected ? severityColor : Colors.transparent,
        glow: isSelected,
        child: Row(
          children: [
            Container(
              width: 4,
              height: 60,
              decoration: BoxDecoration(
                color: severityColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    alert["title"],
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    alert["description"],
                    style: const TextStyle(color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "${alert["machine"]} • ${alert["time"]}",
                    style: TextStyle(
                      fontSize: 12,
                      color: severityColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailPanel(Map<String, dynamic> alert) {
    Color severityColor;
    switch (alert["severity"]) {
      case "Critical":
        severityColor = AppTheme.neonRed;
        break;
      case "High":
        severityColor = AppTheme.neonOrange;
        break;
      case "Medium":
        severityColor = Colors.yellow;
        break;
      default:
        severityColor = AppTheme.neonCyan;
    }

    return NeonCard(
      borderColor: AppTheme.neonOrange,
      glow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  alert["title"],
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: severityColor,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  alert["severity"],
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 1),
                      FlSpot(1, 3),
                      FlSpot(2, 2),
                      FlSpot(3, 5),
                      FlSpot(4, 3),
                      FlSpot(5, 6),
                    ],
                    isCurved: true,
                    color: severityColor,
                    barWidth: 3,
                    belowBarData: BarAreaData(
                      show: true,
                      color: severityColor.withValues(alpha: 0.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            "Root-Cause Analysis",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          NeonCard(
            borderColor: AppTheme.surfaceLight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Cause: ${alert["rootCause"]}",
                  style: const TextStyle(color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 4),
                const Text(
                  "Pattern repeating every 45 minutes.",
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            "Recommended Actions",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.arrow_forward_ios,
                color: AppTheme.neonOrange, size: 16),
            title: Text(alert["action"],
                style: const TextStyle(color: AppTheme.textPrimary)),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  child: const Text("View Details"),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  child: const Text("Acknowledge"),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  child: const Text("Mute Alert"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
