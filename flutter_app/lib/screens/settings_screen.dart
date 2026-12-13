
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/theme_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    try {
      await AuthService.instance.signOut();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to log out. Please try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeService = ThemeService.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'App Settings',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          Card(
            child: AnimatedBuilder(
              animation: themeService,
              builder: (context, child) {
                return SwitchListTile(
                  secondary: Icon(
                    themeService.isDarkMode
                        ? Icons.dark_mode
                        : Icons.light_mode,
                  ),
                  title: const Text('Dark Mode'),
                  subtitle: Text(
                    themeService.isDarkMode
                        ? 'Dark theme is enabled'
                        : 'Light theme is enabled',
                  ),
                  value: themeService.isDarkMode,
                  onChanged: (value) {
                    themeService.setDarkMode(value);
                  },
                );
              },
            ),
          ),

          const SizedBox(height: 30),

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.logout,
                color: Colors.red,
              ),
              title: const Text('Log out'),
              subtitle: const Text(
                'Sign out of your Smart Home account',
              ),
              onTap: () => _logout(context),
            ),
          ),
        ],
      ),
    );
  }
}
