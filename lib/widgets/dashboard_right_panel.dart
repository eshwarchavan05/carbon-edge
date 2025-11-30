import 'package:carbonedge/theme/app_theme.dart';

import 'package:flutter/material.dart';

class DashboardRightPanel extends StatelessWidget {
  final bool isMobile;

  const DashboardRightPanel({super.key, this.isMobile = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isMobile ? double.infinity : 300,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: isMobile
            ? null
            : const Border(
                left: BorderSide(color: AppTheme.surfaceLight, width: 1),
              ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Live Alerts",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _buildAlertCard(
              "Temperature drift\non Kiln B", AppTheme.neonOrange, true),
          _buildAlertCard(
              "Excess vibration\nMotor 7", AppTheme.neonRed, false),
          _buildAlertCard(
              "Airflow deviation\nFurnace Line 2", AppTheme.neonOrange, false),
          const SizedBox(height: 32),
          const Divider(color: AppTheme.surfaceLight),
          const SizedBox(height: 24),
          const Text(
            "Efficiency KPIs",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _buildKPIItem("Current Energy Waste:", "12%"),
          _buildKPIItem("Estimated Monthly Savings:", "₹ 1,50,000"),
          _buildKPIItem("CO₂ Reduction Estimates:", "85 Tons"),
          const SizedBox(height: 32),
          const Divider(color: AppTheme.surfaceLight),
          const SizedBox(height: 24),
          const Text(
            "AI Activity",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _buildKPIItem("AI Detections Today:", "12"),
          _buildKPIItem("Recommendations Generated:", "5"),
          _buildKPIItem("Issues Resolved:", "3"),
        ],
      ),
    );
  }

  Widget _buildAlertCard(String title, Color color, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected ? AppTheme.textPrimary : color.withValues(alpha: 0.5),
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 32,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKPIItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
