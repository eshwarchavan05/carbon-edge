import 'package:carbonedge/bottom_bar/ai_recommendations_screen.dart';
import 'package:carbonedge/bottom_bar/alerts_screen.dart';
import 'package:carbonedge/bottom_bar/connect_scada_screen.dart';
import 'package:carbonedge/bottom_bar/dashboard_screen.dart';
import 'package:carbonedge/bottom_bar/machines_screen.dart';
import 'package:carbonedge/bottom_bar/reports_screen.dart';
import 'package:carbonedge/profile_screen.dart';
import 'package:carbonedge/theme/app_theme.dart';
import 'package:flutter/material.dart';

class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});

  @override
  _MainHomeScreenState createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = <Widget>[
    DashboardScreen(),
    ConnectScadaScreen(),
    MachinesScreen(),
    AlertsScreen(),
    AIRecommendationsScreen(),
    ReportsScreen(),
  ];

  static const List<String> _titles = <String>[
    "Dashboard",
    "Connect SCADA",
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
            color: AppTheme.neonCyan,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person, color: AppTheme.neonCyan),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
        ],
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          border: const Border(
            top: BorderSide(color: AppTheme.surfaceLight, width: 1),
          ),
        ),
        child: BottomNavigationBar(
          selectedItemColor: AppTheme.neonCyan,
          unselectedItemColor: AppTheme.textSecondary,
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppTheme.surface,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.link),
              label: 'Connect',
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
      ),
    );
  }
}
