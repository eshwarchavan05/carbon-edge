import 'package:carbonedge/bottom_bar/ai_recommendations_screen.dart';
import 'package:carbonedge/bottom_bar/alerts_screen.dart';
import 'package:carbonedge/bottom_bar/dashboard_screen.dart';
import 'package:carbonedge/bottom_bar/machines_screen.dart';
import 'package:carbonedge/bottom_bar/reports_screen.dart';
import 'package:carbonedge/profile_screen.dart';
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
    DashboardScreen(), // Dashboard + Landing
    MachinesScreen(), // Data Connection + Machine Detail
    AlertsScreen(), // Alerts & Anomalies
    AIRecommendationsScreen(), // AI Recommendations
    ReportsScreen(), // ESG + Energy Savings
  ];

  static const List<String> _titles = <String>[
    "Dashboard",
    "Machines",
    "Alerts",
    "AI Recommendations",
    "Reports",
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
        automaticallyImplyLeading: false,
        title: Text(
          _titles[_selectedIndex],
          style: const TextStyle(
            color: AppColors.primaryGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person, color: AppColors.primaryGreen),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
        ],
        backgroundColor: Colors.white,
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.5),
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          selectedItemColor: AppColors.primaryGreen,
          unselectedItemColor: Colors.grey,
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed, // required for 5 tabs
          backgroundColor: Colors.white,
          elevation: 0, // Elevation handled by Container shadow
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
            BottomNavigationBarItem(icon: Icon(Icons.lightbulb), label: 'AI'),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart),
              label: 'Reports',
            ),
          ],
        ),
      ),
    );
  }
}
