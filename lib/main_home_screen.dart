import 'package:carbonedge/bottom_bar/ai_recommendations_screen.dart';
import 'package:carbonedge/bottom_bar/alerts_screen.dart';
import 'package:carbonedge/bottom_bar/dashboard_screen.dart';
import 'package:carbonedge/bottom_bar/machines_screen.dart';
import 'package:carbonedge/bottom_bar/reports_screen.dart';
import 'package:carbonedge/theme/colors.dart';
import 'package:flutter/material.dart';

class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});

  @override
  _MainHomeScreenState createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = <Widget>[
    DashboardScreen(),         // Dashboard + Landing
    MachinesScreen(),          // Data Connection + Machine Detail
    AlertsScreen(),            // Alerts & Anomalies
    AIRecommendationsScreen(), // AI Recommendations
    ReportsScreen(),           // ESG + Energy Savings
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Your App Name"),
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: AppColors.primaryGreen,
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed, // required for 5 tabs
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.memory),
            label: 'Machines',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Alerts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.lightbulb),
            label: 'AI',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Reports',
          ),
        ],
      ),
    );
  }
}
