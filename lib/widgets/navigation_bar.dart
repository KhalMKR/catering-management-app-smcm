import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../screens/home_dashboard.dart';
import '../screens/client_list.dart';
import '../screens/invoice_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/bookings_screen.dart';
import '../screens/booking_wizard.dart';
import '../screens/menu_catalog.dart';
import '../screens/staffs_list.dart';

class MainNavigationBar extends StatefulWidget {
  final int initialIndex;
  const MainNavigationBar({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationBar> createState() => _MainNavigationBarState();
}

class _MainNavigationBarState extends State<MainNavigationBar> {
  late int _selectedIndex;
  late final List<Widget> _screens = [
    const HomeDashboard(),
    const BookingsScreenContent(),
    const MenuCatalog(),
    const ClientList(),
    const StaffList(),
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  void _onItemTapped(int index) {
    if (index == 4) {
      _showMoreMenu();
    } else {
      setState(() => _selectedIndex = index);
    }
  }

  void _showMoreMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor, // Dynamic Background
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.grey[400], borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 20),
            _buildMenuItem(
              icon: Icons.people, text: "Staff",
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MainNavigationBar(initialIndex: 4)));
              },
            ),
            _buildMenuItem(
              icon: Icons.description, text: "Invoices",
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const DocumentsScreen()));
              },
            ),
            _buildMenuItem(
              icon: Icons.settings, text: "Settings",
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
              },
            ),
            const Divider(),
            _buildMenuItem(
              icon: Icons.logout, text: "Log Out", isDestructive: true,
              onTap: () {
                Navigator.pop(context);
                _logout();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem({required IconData icon, required String text, required VoidCallback onTap, bool isDestructive = false}) {
    final textColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
    final color = isDestructive ? Colors.red : textColor;

    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
      onTap: onTap,
      trailing: Icon(Icons.chevron_right, color: Theme.of(context).iconTheme.color?.withOpacity(0.5)),
    );
  }

  Future<void> _logout() async {
    try {
      await authService.value.logOut();
      if (mounted) Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Logout failed')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      floatingActionButton: _selectedIndex == 1
          ? FloatingActionButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const BookingWizardPage())),
              backgroundColor: AppTheme.primaryGold,
              child: const Icon(Icons.add, color: Colors.black),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Theme.of(context).brightness == Brightness.dark ? Colors.black : Colors.white,
        selectedItemColor: AppTheme.primaryGold,
        unselectedItemColor: Theme.of(context).textTheme.bodyMedium?.color,
        showUnselectedLabels: true,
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