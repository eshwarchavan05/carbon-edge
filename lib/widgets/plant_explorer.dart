import 'package:carbonedge/theme/app_theme.dart';
import 'package:flutter/material.dart';

class PlantExplorer extends StatefulWidget {
  const PlantExplorer({super.key});

  @override
  State<PlantExplorer> createState() => _PlantExplorerState();
}

class _PlantExplorerState extends State<PlantExplorer> {
  String _selectedItem = "Kiln A";

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: const Border(
          right: BorderSide(color: AppTheme.surfaceLight, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              "Plant Explorer",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search",
                hintStyle: TextStyle(color: AppTheme.textSecondary),
                prefixIcon: Icon(Icons.search, color: AppTheme.textSecondary),
                filled: true,
                fillColor: AppTheme.surfaceLight,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              style: const TextStyle(color: AppTheme.textPrimary),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: [
                _buildSection("Kilns", [
                  _buildItem("Kiln A", AppTheme.neonGreen),
                  _buildItem("Kiln B", AppTheme.neonOrange),
                  _buildItem("Kiln C", AppTheme.neonRed),
                ]),
                _buildSection("Furnaces", [
                  _buildItem("Furnace Line 1", AppTheme.neonGreen),
                  _buildItem("Furnace Line 2", AppTheme.neonGreen),
                  _buildItem("Furnace Line 3", AppTheme.neonOrange),
                ]),
                _buildSection("Motors", [
                  _buildItem("Motor 1", AppTheme.neonGreen),
                  _buildItem("Motor 7", AppTheme.neonRed),
                ]),
                _buildSection("Fans", [
                  _buildItem("Fans 1", AppTheme.neonGreen),
                ]),
                _buildSection("Compressors", [
                  _buildItem("Machine", AppTheme.neonGreen),
                ]),
                _buildSection("Mills", [
                  _buildItem("Mills", AppTheme.neonGreen),
                  _buildItem("Compressors", AppTheme.neonGreen),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return ExpansionTile(
      title: Text(
        title,
        style: const TextStyle(
          color: AppTheme.textPrimary,
          fontWeight: FontWeight.bold,
        ),
      ),
      initiallyExpanded: true,
      iconColor: AppTheme.textSecondary,
      collapsedIconColor: AppTheme.textSecondary,
      children: children,
    );
  }

  Widget _buildItem(String title, Color statusColor) {
    final isSelected = _selectedItem == title;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedItem = title;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.neonCyan.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: isSelected
              ? Border.all(color: AppTheme.neonCyan.withValues(alpha: 0.5))
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: statusColor,
                boxShadow: [
                  BoxShadow(
                    color: statusColor.withValues(alpha: 0.5),
                    blurRadius: 4,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? AppTheme.neonCyan : AppTheme.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
