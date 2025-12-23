// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Dummy states for the toggles
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = true; // Default to true since app is dark

  @override
  Widget build(BuildContext context) {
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
            iconBgColor: Colors.purple.withValues(alpha: 0.2),
            title: "Notifications",
            subtitle: "Push, email preferences",
            trailing: Switch(
              value: _notificationsEnabled,
              activeColor: AppTheme.primaryGold,
              onChanged: (value) {
                setState(() => _notificationsEnabled = value);
              },
            ),
          ),
          
          _buildSettingsTile(
            icon: Icons.language,
            iconColor: Colors.orange,
            iconBgColor: Colors.orange.withValues(alpha: 0.2),
            title: "Language",
            subtitle: "English (US)",
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            onTap: () {},
          ),

          _buildSettingsTile(
            icon: Icons.dark_mode,
            iconColor: Colors.blueGrey,
            iconBgColor: Colors.blueGrey.withValues(alpha: 0.2),
            title: "Dark Mode",
            subtitle: "Switch to dark theme",
            trailing: Switch(
              value: _darkModeEnabled,
              activeColor: AppTheme.primaryGold,
              onChanged: (value) {
                setState(() => _darkModeEnabled = value);
              },
            ),
          ),

          _buildSettingsTile(
            icon: Icons.security,
            iconColor: Colors.redAccent,
            iconBgColor: Colors.redAccent.withValues(alpha: 0.2),
            title: "Security",
            subtitle: "Password, 2FA",
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            onTap: () {},
          ),

          const SizedBox(height: 24),
          _buildSectionHeader("Support"),
          const SizedBox(height: 10),

          _buildSettingsTile(
            icon: Icons.help_outline,
            iconColor: Colors.blue,
            iconBgColor: Colors.blue.withValues(alpha: 0.2),
            title: "Help Center",
            subtitle: "FAQs, tutorials",
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            onTap: () {},
          ),

          _buildSettingsTile(
            icon: Icons.headset_mic,
            iconColor: Colors.green,
            iconBgColor: Colors.green.withValues(alpha: 0.2),
            title: "Contact Support",
            subtitle: "Get help from our team",
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            onTap: () {},
          ),

          _buildSettingsTile(
            icon: Icons.star_rate_rounded,
            iconColor: Colors.amber,
            iconBgColor: Colors.amber.withValues(alpha: 0.2),
            title: "Send Feedback",
            subtitle: "Rate & review the app",
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            onTap: () {},
          ),

          _buildSettingsTile(
            icon: Icons.description,
            iconColor: Colors.grey,
            iconBgColor: Colors.grey.withValues(alpha: 0.2),
            title: "Privacy Policy",
            subtitle: "Terms & conditions",
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white54,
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
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardGrey,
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
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            subtitle,
            style: const TextStyle(color: Colors.white54, fontSize: 13),
          ),
        ),
        trailing: trailing,
      ),
    );
  }
}