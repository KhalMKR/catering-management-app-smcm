// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/theme_service.dart'; // Required for theme switching
import '../services/auth_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;

  // 1. EDIT PROFILE LOGIC (With Dynamic Colors)
  void _showEditProfileDialog() {
    final TextEditingController nameController = TextEditingController(
      text: authService.value.currentUser?.displayName ?? '',
    );
    
    // Grab theme colors
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final hintColor = Theme.of(context).textTheme.bodyMedium?.color;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        title: Text("Update Profile", style: TextStyle(color: textColor)),
        content: TextField(
          controller: nameController,
          style: TextStyle(color: textColor),
          decoration: InputDecoration(
            labelText: "Display Name",
            labelStyle: TextStyle(color: hintColor),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: hintColor ?? Colors.grey)),
            focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.primaryGold)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel", style: TextStyle(color: hintColor)),
          ),
          TextButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                await authService.value.updateUsername(username: nameController.text);
                if (mounted) Navigator.pop(context);
                setState(() {}); // Refresh UI to show new name
              }
            },
            child: const Text("Save", style: TextStyle(color: AppTheme.primaryGold)),
          ),
        ],
      ),
    );
  }


  // 3. DELETE ACCOUNT LOGIC
  Future<void> _handleDeleteAccount() async {
    final confirm = await _showConfirmationDialog(
      title: "Delete Account",
      content: "This action is irreversible. All your data will be lost. Are you sure?",
      confirmText: "Delete",
      isDangerous: true,
    );

    if (confirm == true) {
      try {
         // In a real app, you might need to re-authenticate the user first.
         // For now, we assume the user is logged in.
         ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(content: Text("Please contact support to delete account for safety.")),
         );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }

  Future<bool?> _showConfirmationDialog({
    required String title,
    required String content,
    required String confirmText,
    required bool isDangerous,
  }) {
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final subTextColor = Theme.of(context).textTheme.bodyMedium?.color;

    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        title: Text(title, style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        content: Text(content, style: TextStyle(color: subTextColor)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("Cancel", style: TextStyle(color: subTextColor)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirmText, style: TextStyle(color: isDangerous ? Colors.red : AppTheme.primaryGold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 4. RESTORED THEME LISTENER
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeService.themeMode,
      builder: (context, currentMode, _) {
        final bool isDark = currentMode == ThemeMode.dark;
        
        // Dynamic Text Colors
        final textColor = Theme.of(context).textTheme.bodyLarge?.color;
        final subTextColor = Theme.of(context).textTheme.bodyMedium?.color;

        // Get current user details
        final user = authService.value.currentUser;
        final displayName = user?.displayName ?? "User";
        final email = user?.email ?? "No Email";

        return Scaffold(
          appBar: AppBar(
            title: const Text("Settings"),
            centerTitle: false,
            // AppBar color is handled by Theme now
          ),
          body: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // PROFILE HEADER (Clickable)
              GestureDetector(
                onTap: _showEditProfileDialog,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppTheme.primaryGold,
                      child: Text(
                        displayName.isNotEmpty ? displayName[0].toUpperCase() : "U", 
                        style: const TextStyle(fontSize: 24, color: Colors.black, fontWeight: FontWeight.bold)
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(displayName, style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold)),
                        Text(email, style: TextStyle(color: subTextColor, fontSize: 14)),
                        const SizedBox(height: 4),
                        const Text("Tap to edit profile", style: TextStyle(color: AppTheme.primaryGold, fontSize: 12)),
                      ],
                    )
                  ],
                ),
              ),
              const SizedBox(height: 24),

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
                  // 5. RESTORED THEME TOGGLE
                  onChanged: (value) => ThemeService.toggleTheme(value),
                ),
              ),

              const SizedBox(height: 24),
              _buildSectionHeader("Support"),
              const SizedBox(height: 10),

              _buildSettingsTile(
                icon: Icons.help_outline,
                iconColor: Colors.blue,
                iconBgColor: Colors.blue.withOpacity(0.2),
                title: "Help Center",
                subtitle: "FAQs, tutorials",
                trailing: Icon(Icons.arrow_forward_ios, size: 16, color: subTextColor),
                onTap: () {},
              ),

              const SizedBox(height: 24),
              _buildSectionHeader("Account Action"),
              const SizedBox(height: 10),


              // DELETE ACCOUNT TILE
              _buildSettingsTile(
                icon: Icons.delete_forever,
                iconColor: Colors.red,
                iconBgColor: Colors.red.withOpacity(0.2),
                title: "Delete Account",
                subtitle: "Permanently remove data",
                trailing: Icon(Icons.arrow_forward_ios, size: 16, color: subTextColor),
                onTap: _handleDeleteAccount,
              ),

              const SizedBox(height: 40),
              Center(
                child: Text(
                  "v1.0.0 (Build 12)",
                  style: TextStyle(color: subTextColor?.withOpacity(0.5), fontSize: 12),
                ),
              ),
              const SizedBox(height: 20),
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
          color: Theme.of(context).textTheme.bodyMedium?.color, // Dynamic Header Color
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
    // Dynamic Tile Colors
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final subTextColor = Theme.of(context).textTheme.bodyMedium?.color;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor, // Dynamic Background
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48, height: 48,
          decoration: BoxDecoration(color: iconBgColor, shape: BoxShape.circle),
          child: Icon(icon, color: iconColor, size: 24),
        ),
        title: Text(title, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(subtitle, style: TextStyle(color: subTextColor, fontSize: 13)),
        ),
        trailing: trailing,
      ),
    );
  }
}