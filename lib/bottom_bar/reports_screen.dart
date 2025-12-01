import 'dart:io';

import 'package:csv/csv.dart';
import 'package:excel/excel.dart' as excel_lib;
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';

import 'package:pdf/widgets.dart' as pw;
import 'package:percent_indicator/circular_percent_indicator.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String selectedReportType = "Monthly Summary";
  String selectedDateRange = "Last 30 Days";

  final List<Map<String, dynamic>> emissionsData = [
    {'month': 'Jan', 'actual': 42.0, 'predicted': 38.0, 'target': 30.0},
    {'month': 'Feb', 'actual': 45.0, 'predicted': 40.0, 'target': 31.0},
    {'month': 'Mar', 'actual': 40.0, 'predicted': 39.0, 'target': 30.0},
    {'month': 'Apr', 'actual': 38.0, 'predicted': 37.0, 'target': 29.0},
    {'month': 'May', 'actual': 36.0, 'predicted': 35.0, 'target': 28.0},
    {'month': 'Jun', 'actual': 34.0, 'predicted': 34.0, 'target': 27.0},
  ];

  final List<Map<String, String>> pastReports = [
    {'name': 'ESG Report – Sep 2025', 'type': 'PDF', 'size': '1.2 MB'},
    {'name': 'AI Insights – Oct 2025', 'type': 'XLSX', 'size': '800 KB'},
    {'name': 'Energy Savings - Q3 2025', 'type': 'PDF', 'size': '950 KB'},
    {'name': 'Carbon Audit – 2025', 'type': 'PDF', 'size': '2.1 MB'},
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Reports & ESG Analytics",
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 32),

          // Top Row: ESG Score + Chart
          LayoutBuilder(
            builder: (context, constraints) {
              final bool isWide = constraints.maxWidth > 900;
              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: _buildESGScoreCard()),
                    const SizedBox(width: 24),
                    Expanded(flex: 3, child: _buildEmissionsChart()),
                  ],
                );
              } else {
                return Column(
                  children: [
                    _buildESGScoreCard(),
                    const SizedBox(height: 24),
                    _buildEmissionsChart(),
                  ],
                );
              }
            },
          ),

          const SizedBox(height: 40),
          _buildGenerateReportSection(),
          const SizedBox(height: 40),
          _buildPastReportsList(),
        ],
      ),
    );
  }

  Widget _buildESGScoreCard() {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const Text(
              "ESG Performance Score",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            CircularPercentIndicator(
              radius: 100,
              lineWidth: 16,
              percent: 0.88,
              center: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text("88", style: TextStyle(fontSize: 56, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text("Excellent", style: TextStyle(fontSize: 18, color: Colors.green, fontWeight: FontWeight.w600)),
                ],
              ),
              progressColor: Colors.green,
              backgroundColor: Colors.grey.shade300,
              circularStrokeCap: CircularStrokeCap.round,
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: const [
                _ESGStat(label: "Environmental", value: "92%", color: Colors.green),
                _ESGStat(label: "Social", value: "85%", color: Colors.blue),
                _ESGStat(label: "Governance", value: "87%", color: Colors.purple),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmissionsChart() {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "CO₂ Emissions (tCO₂e)",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 300,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) => Text(value.toInt().toString()),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(months[value.toInt()], style: const TextStyle(fontSize: 12)),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: const FlGridData(show: true),
                  borderData: FlBorderData(show: false),
                  barGroups: emissionsData.asMap().entries.map((entry) {
                    int index = entry.key;
                    var data = entry.value;
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(toY: data['actual'], color: Colors.red.shade400, width: 16),
                        BarChartRodData(toY: data['predicted'], color: Colors.orange.shade600, width: 16),
                        BarChartRodData(toY: data['target'], color: Colors.green.shade600, width: 16),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                _LegendItem(color: Colors.red, label: "Actual"),
                SizedBox(width: 24),
                _LegendItem(color: Colors.orange, label: "Predicted"),
                SizedBox(width: 24),
                _LegendItem(color: Colors.green, label: "Target"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenerateReportSection() {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Generate New Report", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                final bool row = constraints.maxWidth > 600;
                return row
                    ? Row(
                        children: [
                          Expanded(child: _buildDropdown("Report Type", selectedReportType, ["Monthly Summary", "Quarterly Report", "Annual ESG Report"])),
                          const SizedBox(width: 16),
                          Expanded(child: _buildDropdown("Date Range", selectedDateRange, ["Last 7 Days", "Last 30 Days", "Year to Date", "Custom Range"])),
                        ],
                      )
                    : Column(
                        children: [
                          _buildDropdown("Report Type", selectedReportType, ["Monthly Summary", "Quarterly Report", "Annual ESG Report"]),
                          const SizedBox(height: 16),
                          _buildDropdown("Date Range", selectedDateRange, ["Last 7 Days", "Last 30 Days", "Year to Date", "Custom Range"]),
                        ],
                      );
              },
            ),
            const SizedBox(height: 32),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _exportPDF(),
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text("Export as PDF"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16)),
                ),
                ElevatedButton.icon(
                  onPressed: () => _exportExcel(),
                  icon: const Icon(Icons.table_chart),
                  label: const Text("Export as Excel"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16)),
                ),
                ElevatedButton.icon(
                  onPressed: () => _exportCSV(),
                  icon: const Icon(Icons.download),
                  label: const Text("Export as CSV"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: (val) => setState(() => val == "Monthly Summary" ? selectedReportType = val! : selectedDateRange = val!),
    );
  }

  Widget _buildPastReportsList() {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Past Reports", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...pastReports.map((report) => Column(
                  children: [
                    ListTile(
                      leading: Icon(report['type'] == 'PDF' ? Icons.picture_as_pdf : Icons.table_chart, color: Colors.grey[600]),
                      title: Text(report['name']!, style: const TextStyle(fontWeight: FontWeight.w500)),
                      subtitle: Text("${report['type']} • ${report['size']}"),
                      trailing: TextButton.icon(
                        onPressed: () => _simulateDownload(report['name']!),
                        icon: const Icon(Icons.download, size: 18),
                        label: const Text("Download"),
                      ),
                    ),
                    const Divider(height: 1),
                  ],
                )),
          ],
        ),
      ),
    );
  }

  // EXPORT FUNCTIONS
  Future<void> _exportPDF() async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (context) => pw.Column(
          children: [
            pw.Text("ESG Report - $selectedReportType", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 20),
            pw.Text("Date Range: $selectedDateRange"),
            pw.SizedBox(height: 40),
            pw.Text("ESG Score: 88/100 - Excellent", style: const pw.TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );

    final dir = await getTemporaryDirectory();
    final file = File("${dir.path}/ESG_Report_${DateTime.now().millisecondsSinceEpoch}.pdf");
    await file.writeAsBytes(await pdf.save());
    OpenFile.open(file.path);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("PDF exported successfully!")));
    }
  }

  Future<void> _exportExcel() async {
    var excel = excel_lib.Excel.createExcel();
    excel_lib.Sheet sheet = excel['ESG Report'];

    sheet.appendRow([
      excel_lib.TextCellValue('Month'),
      excel_lib.TextCellValue('Actual Emissions'),
      excel_lib.TextCellValue('Predicted'),
      excel_lib.TextCellValue('Target')
    ]);
    for (var data in emissionsData) {
      sheet.appendRow([
        excel_lib.TextCellValue(data['month']),
        excel_lib.DoubleCellValue(data['actual']),
        excel_lib.DoubleCellValue(data['predicted']),
        excel_lib.DoubleCellValue(data['target'])
      ]);
    }

    final dir = await getTemporaryDirectory();
    final file = File("${dir.path}/ESG_Report_${DateTime.now().millisecondsSinceEpoch}.xlsx");
    file.writeAsBytesSync(excel.encode()!);
    OpenFile.open(file.path);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Excel file exported!")));
    }
  }

  Future<void> _exportCSV() async {
    List<List<dynamic>> rows = [
      ["Month", "Actual", "Predicted", "Target"],
      ...emissionsData.map((e) => [e['month'], e['actual'], e['predicted'], e['target']])
    ];

    String csv = const ListToCsvConverter().convert(rows);
    final dir = await getTemporaryDirectory();
    final file = File("${dir.path}/emissions_${DateTime.now().millisecondsSinceEpoch}.csv");
    await file.writeAsString(csv);
    OpenFile.open(file.path);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("CSV exported!")));
    }
  }

  void _simulateDownload(String name) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Downloading $name...")));
  }
}

class _ESGStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _ESGStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(Icons.bar_chart, color: color, size: 32),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(color: Colors.grey[600])),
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
        Container(width: 16, height: 16, color: color),
        const SizedBox(width: 8),
        Text(label),
      ],
    );
  }
}