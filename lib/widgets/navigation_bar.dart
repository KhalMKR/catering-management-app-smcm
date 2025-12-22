import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// Import your teammates' screens here as they finish them
// import '../screens/home_dashboard.dart';
// import '../screens/booking_wizard.dart';
// import '../screens/menu_catalog.dart';
import '../screens/client_list.dart';

class MainNavigationBar extends StatefulWidget {
  const MainNavigationBar({super.key});

  @override
  State<MainNavigationBar> createState() => _MainNavigationBarState();
}

class _MainNavigationBarState extends State<MainNavigationBar> {
  int _selectedIndex = 3; // Start on the 'Clients' tab

  // List of screens to navigate between
  final List<Widget> _screens = [
    const Center(child: Text("Dashboard (Haziq)")), // Replace with HomeDashboard()
    const Center(child: Text("Bookings (Norman)")), // Replace with BookingWizard()
    const Center(child: Text("Menu (Saiful)")),    // Replace with MenuCatalog()
    const ClientList(),   // HERE is your new screen!
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppTheme.backgroundBlack,
        selectedItemColor: AppTheme.primaryGold,
        unselectedItemColor: Colors.white54,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Bookings'),
          BottomNavigationBarItem(icon: Icon(Icons.restaurant_menu), label: 'Menu'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Clients'),
        ],
      ),
    );
  }
}