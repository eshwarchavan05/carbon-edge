import 'package:carbonedge/theme/app_theme.dart';
import 'package:carbonedge/widgets/neon_card.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Reports & ESG Analytics",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              bool isWide = constraints.maxWidth > 900;
              return Flex(
                direction: isWide ? Axis.horizontal : Axis.vertical,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: isWide ? 2 : 0,
                    child: _buildESGScoreCard(),
                  ),
                  if (isWide) const SizedBox(width: 24) else const SizedBox(height: 24),
                  Expanded(
                    flex: isWide ? 3 : 0,
                    child: _buildEmissionsChart(),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          _buildGenerateReportSection(),
          const SizedBox(height: 24),
          _buildPastReportsList(),
        ],
      ),
    );
  }

  Widget _buildESGScoreCard() {
    return NeonCard(
      child: Column(
        children: [
          const Text(
            "ESG Performance Score",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          CircularPercentIndicator(
            radius: 100.0,
            lineWidth: 16.0,
            percent: 0.88,
            center: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "88/100",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 36.0,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  "Excellent",
                  style: TextStyle(
                    fontSize: 14.0,
                    color: AppTheme.neonGreen,
                  ),
                ),
              ],
            ),
            circularStrokeCap: CircularStrokeCap.round,
            backgroundColor: AppTheme.surfaceLight,
            progressColor: AppTheme.neonGreen,
            animation: true,
          ),
          const SizedBox(height: 24),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _ESGStat(label: "Scope 1", value: "55%", color: AppTheme.neonGreen),
              _ESGStat(label: "Scope 2", value: "30%", color: AppTheme.neonCyan),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmissionsChart() {
    return NeonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "CO₂ Emissions Comparison",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 300,
            child: BarChart(
              BarChartData(
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const titles = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
                        if (value.toInt() < titles.length) {
                          return Text(
                            titles[value.toInt()],
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 10,
                            ),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(6, (index) {
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: (index + 1) * 2.0 + 5,
                        color: AppTheme.neonCyan,
                        width: 12,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      BarChartRodData(
                        toY: (index + 1) * 1.5 + 3,
                        color: AppTheme.neonOrange,
                        width: 12,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      BarChartRodData(
                        toY: (index + 1) * 1.0 + 2,
                        color: AppTheme.surfaceLight,
                        width: 12,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendItem(color: AppTheme.neonCyan, label: "Actual"),
              SizedBox(width: 16),
              _LegendItem(color: AppTheme.neonOrange, label: "Predicted"),
              SizedBox(width: 16),
              _LegendItem(color: AppTheme.surfaceLight, label: "Reduction"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGenerateReportSection() {
    return NeonCard(
      borderColor: AppTheme.neonOrange,
      glow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Generate Report",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              return constraints.maxWidth > 600
                  ? Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: "Monthly Summary",
                            items: [
                              "Monthly Summary",
                              "Quarterly Report",
                              "Annual Audit"
                            ]
                                .map((e) =>
                                    DropdownMenuItem(value: e, child: Text(e)))
                                .toList(),
                            onChanged: (val) {},
                            decoration: const InputDecoration(
                              labelText: "Report Type",
                            ),
                            dropdownColor: AppTheme.surfaceLight,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: "Last 30 Days",
                            items: [
                              "Last 7 Days",
                              "Last 30 Days",
                              "Year to Date"
                            ]
                                .map((e) =>
                                    DropdownMenuItem(value: e, child: Text(e)))
                                .toList(),
                            onChanged: (val) {},
                            decoration: const InputDecoration(
                              labelText: "Date Range",
                            ),
                            dropdownColor: AppTheme.surfaceLight,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        DropdownButtonFormField<String>(
                          value: "Monthly Summary",
                          items: [
                            "Monthly Summary",
                            "Quarterly Report",
                            "Annual Audit"
                          ]
                              .map((e) =>
                                  DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (val) {},
                          decoration: const InputDecoration(
                            labelText: "Report Type",
                          ),
                          dropdownColor: AppTheme.surfaceLight,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: "Last 30 Days",
                          items: [
                            "Last 7 Days",
                            "Last 30 Days",
                            "Year to Date"
                          ]
                              .map((e) =>
                                  DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (val) {},
                          decoration: const InputDecoration(
                            labelText: "Date Range",
                          ),
                          dropdownColor: AppTheme.surfaceLight,
                        ),
                      ],
                    );
            },
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text("Export as PDF"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.neonOrange,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.table_chart),
                label: const Text("Export as CSV"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.surfaceLight,
                  foregroundColor: AppTheme.textPrimary,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.grid_on),
                label: const Text("Export as XLSX"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.surfaceLight,
                  foregroundColor: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPastReportsList() {
    return NeonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Past Reports",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _buildReportItem("ESG Report – Sep 2025", "PDF", "1.2 MB"),
          const Divider(color: AppTheme.surfaceLight),
          _buildReportItem("AI Insights – Oct 2025", "XLSX", "800 KB"),
          const Divider(color: AppTheme.surfaceLight),
          _buildReportItem("Energy Savings - Q3", "PDF", "950 KB"),
        ],
      ),
    );
  }

  Widget _buildReportItem(String name, String type, String size) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        type == "PDF" ? Icons.picture_as_pdf : Icons.table_chart,
        color: AppTheme.textSecondary,
      ),
      title: Text(name, style: const TextStyle(color: AppTheme.textPrimary)),
      subtitle: Text("$type • $size",
          style: const TextStyle(color: AppTheme.textSecondary)),
      trailing: TextButton.icon(
        onPressed: () {},
        icon: const Icon(Icons.download, size: 16),
        label: const Text("Download"),
        style: TextButton.styleFrom(foregroundColor: AppTheme.neonCyan),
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

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: AppTheme.textSecondary)),
      ],
    );
  }
}
