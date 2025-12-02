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
      "rootCauseDetail":
          "Pattern repeating every 45 minutes.\nDrift destated to SCADA threshold.",
      "action": "Reduce secondary airflow by 4% for 12 minutes",
      "additionalActions": ["Stabilize feed rate"],
      "eventLog":
          "08:21 — Temperature drift exceeded baseline\n08:23 — AI detected imbalance on Fan 3",
    },
    {
      "title": "AI Anomaly Detected",
      "description": "AI identified secondary airflow imbalance.",
      "machine": "Motor 7",
      "time": "08:20:10",
      "severity": "High",
      "rootCause": "Bearing wear detected",
      "rootCauseDetail": "Pattern repeating every 45 minutes.",
      "action": "Schedule maintenance check",
      "additionalActions": [],
      "eventLog":
          "08:19 — Motor vibration increased\n08:20 — AI detected bearing anomaly",
    },
    {
      "title": "Pressure Fluctuation",
      "description": "Erratic pressure readings.",
      "machine": "Pump B",
      "time": "08:21:55",
      "severity": "Medium",
      "rootCause": "Valve sticking",
      "rootCauseDetail": "Pattern repeating every 45 minutes.",
      "action": "Cycle valve manually",
      "additionalActions": [],
      "eventLog":
          "08:20 — Pressure variance detected\n08:21 — Valve response delayed",
    },
    {
      "title": "Minor Vibration",
      "description": "Low-level harmonic imbalance.",
      "machine": "Fan 3",
      "time": "08:19:30",
      "severity": "Low",
      "rootCause": "Loose mounting bolt",
      "rootCauseDetail": "Pattern repeating every 45 minutes.",
      "action": "Tighten during next shift",
      "additionalActions": [],
      "eventLog":
          "08:18 — Vibration baseline exceeded\n08:19 — Harmonic frequency detected",
    },
  ];

  final Map<String, bool> _severityFilters = {
    "Critical": true,
    "High": true,
    "Medium": true,
    "Low": true,
  };

  final Map<String, bool> _sensorFilters = {
    "Kilns": true,
    "Furnaces": false,
    "Vibration": true,
    "Pressure": false,
    "Compressors": false,
    "Airflow": false,
    "Load": false,
    "Mills": false,
  };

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
                SizedBox(width: 260, child: _buildFiltersPanel()),
                const SizedBox(width: 20),
                // Center Panel: Alert List
                Expanded(flex: 2, child: _buildAlertList()),
                const SizedBox(width: 20),
                // Right Panel: Details
                Expanded(
                  flex: 2,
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
              _buildAlertList(isScrollable: false),
            ],
          );
        }
      },
    );
  }

  Widget _buildFiltersPanel() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.surfaceLight.withValues(alpha: 0.3)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Alert Filter Controls",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildFilterChip(
                  "Critical",
                  AppTheme.neonRed,
                  _severityFilters["Critical"]!,
                ),
                _buildFilterChip(
                  "High",
                  AppTheme.neonOrange,
                  _severityFilters["High"]!,
                ),
                _buildFilterChip(
                  "Medium",
                  Colors.yellow.shade700,
                  _severityFilters["Medium"]!,
                ),
                _buildFilterChip(
                  "Low",
                  AppTheme.neonCyan,
                  _severityFilters["Low"]!,
                ),
              ],
            ),
            const SizedBox(height: 32),
            const Text(
              "Sensor Type Filters",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            ..._sensorFilters.entries.map((entry) {
              return _buildSwitchFilter(entry.key, entry.value);
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, Color color, bool isActive) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _severityFilters[label] = !_severityFilters[label]!;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? color.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive
                ? color
                : AppTheme.surfaceLight.withValues(alpha: 0.3),
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? color : AppTheme.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchFilter(String label, bool value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
          ),
          Switch(
            value: value,
            onChanged: (val) {
              setState(() {
                _sensorFilters[label] = val;
              });
            },
            activeTrackColor: AppTheme.neonOrange.withValues(alpha: 0.5),
            activeColor: AppTheme.neonOrange,
            inactiveThumbColor: Colors.grey,
            inactiveTrackColor: Colors.grey.withValues(alpha: 0.3),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertList({bool isScrollable = true}) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.surfaceLight.withValues(alpha: 0.3)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          isScrollable
              ? Expanded(
                  child: ListView.separated(
                    itemCount: _alerts.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return _buildAlertCard(index);
                    },
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _alerts.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return _buildAlertCard(index);
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildAlertCard(int index) {
    final alert = _alerts[index];
    final isSelected = index == _selectedAlertIndex;
    Color severityColor = _getSeverityColor(alert["severity"]);

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedAlertIndex = index;
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? severityColor
                : AppTheme.surfaceLight.withValues(alpha: 0.2),
            width: 1.5,
          ),
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(
                width: 4,
                decoration: BoxDecoration(
                  color: severityColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(8),
                    bottomLeft: Radius.circular(8),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        alert["title"],
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        alert["description"],
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text(
                            alert["machine"],
                            style: TextStyle(
                              fontSize: 12,
                              color: severityColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Text(
                            " • ",
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            alert["time"],
                            style: TextStyle(
                              fontSize: 12,
                              color: severityColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailPanel(Map<String, dynamic> alert) {
    Color severityColor = _getSeverityColor(alert["severity"]);

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.neonOrange.withValues(alpha: 0.6),
          width: 1.5,
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: severityColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    alert["severity"],
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.all(16),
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
                        color: severityColor.withValues(alpha: 0.2),
                      ),
                      dotData: FlDotData(show: true),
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
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Root-Cause Analysis:",
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Cause: ${alert["rootCause"]}",
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    alert["rootCauseDetail"] ??
                        "Pattern repeating every 45 minutes.",
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "Recommended Actions",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.arrow_forward_ios,
                    color: AppTheme.neonOrange,
                    size: 14,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      alert["action"],
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if ((alert["additionalActions"] as List).isNotEmpty) ...[
              const SizedBox(height: 8),
              ...((alert["additionalActions"] as List).map((action) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.arrow_forward_ios,
                          color: AppTheme.neonOrange,
                          size: 14,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            action,
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          color: AppTheme.neonOrange,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList()),
            ],
            if (alert["eventLog"] != null) ...[
              const SizedBox(height: 24),
              const Text(
                "Full Event Log",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  alert["eventLog"],
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildActionButton("View Details", AppTheme.neonCyan),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActionButton("Acknowledge", AppTheme.neonCyan),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActionButton("Mute Alert", AppTheme.neonCyan),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(String label, Color color) {
    return OutlinedButton(
      onPressed: () {},
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: color),
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }

  Color _getSeverityColor(String severity) {
    switch (severity) {
      case "Critical":
        return AppTheme.neonRed;
      case "High":
        return AppTheme.neonOrange;
      case "Medium":
        return Colors.yellow.shade700;
      default:
        return AppTheme.neonCyan;
    }
  }
}
