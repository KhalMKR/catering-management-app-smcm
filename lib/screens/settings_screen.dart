import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/theme_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeService.themeMode,
      builder: (context, currentMode, _) {
        final bool isDark = currentMode == ThemeMode.dark;

        return Scaffold(
          appBar: AppBar(
            title: const Text("Settings"),
            centerTitle: false,
          ),
          body: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _buildSectionHeader("App Settings"),
              const SizedBox(height: 10),
              
              _buildSettingsTile(
                icon: Icons.notifications,
                iconColor: Colors.purple,
                iconBgColor: Colors.purple.withOpacity(0.2),
                title: "Notifications",
                subtitle: "Push, email preferences",
                trailing: Switch(
                  value: _notificationsEnabled,
                  activeColor: AppTheme.primaryGold,
                  onChanged: (value) => setState(() => _notificationsEnabled = value),
                ),
              ),

              _buildSettingsTile(
                icon: Icons.dark_mode,
                iconColor: Colors.blueGrey,
                iconBgColor: Colors.blueGrey.withOpacity(0.2),
                title: "Dark Mode",
                subtitle: isDark ? "Dark theme active" : "Light theme active",
                trailing: Switch(
                  value: isDark,
                  activeColor: AppTheme.primaryGold,
                  onChanged: (value) => ThemeService.toggleTheme(value),
                ),
              ),
              
            ],
          ),
        );
      }
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(
        title,
        style: TextStyle(
          color: Theme.of(context).textTheme.bodyMedium?.color,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String subtitle,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final subTextColor = Theme.of(context).textTheme.bodyMedium?.color;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor, 
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: iconBgColor,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 24),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            subtitle,
            style: TextStyle(color: subTextColor, fontSize: 13),
          ),
        ),
        trailing: trailing,
      ),
    );
  }
}