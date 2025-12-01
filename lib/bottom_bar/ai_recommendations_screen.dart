import 'package:carbonedge/data/machine_data.dart';
import 'package:carbonedge/theme/app_theme.dart';
import 'package:carbonedge/widgets/neon_card.dart';
import 'package:flutter/material.dart';

class AIRecommendationsScreen extends StatefulWidget {
  const AIRecommendationsScreen({super.key});

  @override
  State<AIRecommendationsScreen> createState() =>
      _AIRecommendationsScreenState();
}

class _AIRecommendationsScreenState extends State<AIRecommendationsScreen> {
  int _selectedIndex = 0;

  final List<Map<String, dynamic>> _recommendations = [
    {
      "title": "Reduce Secondary Airflow by 4%",
      "description":
          "Detected +6°C temperature drift due to secondary fan imbalance. Stabilizing airflow will stabilize thermal profile.",
      "impact": "High Impact",
      "fuelSavings": "3.4%",
      "moneySaved": "₹1.2L",
      "co2Reduced": "14 tons",
      "machine": MachineData.machines[0],
      "time": "08:29:10",
      "reasoning": [
        "Temperature drift: +6°C trending upward",
        "Fan imbalance is the repeated causal factor every 42 mins.",
        "Load curve deviation: 11% above baseline"
      ]
    },
    {
      "title": "Optimize Kiln Preheat Cycle",
      "description":
          "AI identified inefficient preheat resulting in extended energy consumption.",
      "impact": "Medium Impact",
      "fuelSavings": "2.1%",
      "moneySaved": "₹1.2L",
      "co2Reduced": "0.99L",
      "machine": MachineData.machines[1],
      "time": "08:20:10",
      "reasoning": [
        "Preheat duration exceeds optimal by 15%",
        "Thermal efficiency drop detected"
      ]
    },
    {
      "title": "Stabilize Feed Rate in Mill B",
      "description":
          "Load curve deviation detected, causing chaotic erratic power draw.",
      "impact": "Medium Impact",
      "fuelSavings": "1.9%",
      "moneySaved": "₹1.9L",
      "co2Reduced": "6 tons",
      "machine": "Mill B",
      "time": "08:19:30",
      "reasoning": [
        "Feed rate variance > 5%",
        "Power draw oscillation detected"
      ]
    },
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isWide = constraints.maxWidth > 900;

        if (isWide) {
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: ListView.separated(
                    itemCount: _recommendations.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      return _buildRecommendationCard(index, true);
                    },
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  flex: 2,
                  child: _buildDetailPanel(_recommendations[_selectedIndex]),
                ),
              ],
            ),
          );
        } else {
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: _recommendations.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              return _buildRecommendationCard(index, false);
            },
          );
        }
      },
    );
  }

  Widget _buildRecommendationCard(int index, bool isWide) {
    final rec = _recommendations[index];
    final isSelected = index == _selectedIndex && isWide;
    final isHighImpact = rec["impact"] == "High Impact";

    return GestureDetector(
      onTap: () {
        if (isWide) {
          setState(() {
            _selectedIndex = index;
          });
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => Scaffold(
                appBar: AppBar(
                  title: const Text("Recommendation Details"),
                  backgroundColor: AppTheme.background,
                ),
                body: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: _buildDetailPanel(rec),
                ),
              ),
            ),
          );
        }
      },
      child: NeonCard(
        borderColor: isSelected
            ? AppTheme.neonCyan
            : (isHighImpact ? AppTheme.neonRed : AppTheme.neonOrange),
        glow: isSelected,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    rec["title"],
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isHighImpact
                        ? AppTheme.neonRed.withValues(alpha: 0.2)
                        : AppTheme.neonOrange.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: isHighImpact
                          ? AppTheme.neonRed
                          : AppTheme.neonOrange,
                    ),
                  ),
                  child: Text(
                    rec["impact"],
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isHighImpact
                          ? AppTheme.neonRed
                          : AppTheme.neonOrange,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              rec["description"],
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildMetric("Fuel Savings", rec["fuelSavings"]),
                _buildMetric("Money Saved", rec["moneySaved"]),
                _buildMetric("CO₂ Reduced", rec["co2Reduced"]),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailPanel(Map<String, dynamic> rec) {
    return NeonCard(
      borderColor: AppTheme.neonCyan,
      glow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Selected Recommendation",
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "${rec["machine"]} • ${rec["time"]}",
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          // Placeholder for Heatmap Image
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.surfaceLight),
            ),
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.heat_pump, size: 48, color: AppTheme.neonOrange),
                  SizedBox(height: 8),
                  Text("Thermal Profile Heatmap",
                      style: TextStyle(color: AppTheme.textSecondary)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            "AI Reasoning Breakdown",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(
            (rec["reasoning"] as List).length,
            (index) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("• ",
                      style: TextStyle(color: AppTheme.neonCyan)),
                  Expanded(
                    child: Text(
                      rec["reasoning"][index],
                      style: const TextStyle(color: AppTheme.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.neonOrange,
                  ),
                  child: const Text("Approve & Apply"),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.textPrimary,
                    side: const BorderSide(color: AppTheme.surfaceLight),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text("Reject"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
