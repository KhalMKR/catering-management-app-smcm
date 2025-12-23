import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';

// Import your screens
import '../screens/home_dashboard.dart';
import '../screens/client_list.dart';
import '../screens/invoice_screen.dart'; // Needed for navigation from the popup

class MainNavigationBar extends StatefulWidget {
  const MainNavigationBar({super.key});

  @override
  State<MainNavigationBar> createState() => _MainNavigationBarState();
}

class _MainNavigationBarState extends State<MainNavigationBar> {
  int _selectedIndex = 0;

  // Root screens for the first 4 tabs
  final List<Widget> _screens = [
    const HomeDashboard(),
    const Center(child: Text("Bookings (Norman)")), // Placeholder
    const Center(child: Text("Menu (Saiful)")),     // Placeholder
    const ClientList(),
    const Center(child: Text("More")), // Placeholder, we won't render this directly
  ];

  void _onItemTapped(int index) {
    if (index == 4) {
      _showMoreMenu();
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  void _showMoreMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            
            // Menu Items
            _buildMenuItem(
              icon: Icons.people, 
              text: "Staff", 
              onTap: () {
                Navigator.pop(context);
                // Navigate to Staff screen when ready
              }
            ),
            _buildMenuItem(
              icon: Icons.description, 
              text: "Invoices", 
              onTap: () {
                Navigator.pop(context); // Close the popup
                Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (context) => const DocumentsScreen())
                );
              }
            ),
            _buildMenuItem(
              icon: Icons.settings, 
              text: "Settings", 
              onTap: () {
                Navigator.pop(context);
                // Navigate to Settings
              }
            ),
            const Divider(),
            _buildMenuItem(
              icon: Icons.logout, 
              text: "Log Out", 
              isDestructive: true,
              onTap: () {
                Navigator.pop(context);
                _logout();
              }
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon, 
    required String text, 
    required VoidCallback onTap,
    bool isDestructive = false
  }) {
    return ListTile(
      leading: Icon(
        icon, 
        color: isDestructive ? Colors.red : Colors.black87
      ),
      title: Text(
        text,
        style: TextStyle(
          color: isDestructive ? Colors.red : Colors.black87,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: onTap,
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
    );
  }

  Future<void> _logout() async {
    try {
      await authService.value.logOut();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Logout failed'))
        );
      }
    }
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
          BottomNavigationBarItem(icon: Icon(Icons.more_horiz), label: 'More'), 
        ],
      ),
    );
  }
}