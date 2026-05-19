import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/bookings_provider.dart';
import '../../widgets/app_drawer.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      drawer: const AppDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(20.0),
        children: [
          // Section 1: Appearance
          _buildSectionHeader(context, 'Appearance'),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(
                    themeProvider.isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    color: theme.primaryColor,
                  ),
                  title: const Text('Dark Mode'),
                  subtitle: const Text('Adjust application appearance to dark theme'),
                  value: themeProvider.isDarkMode,
                  onChanged: (bool value) {
                    themeProvider.toggleTheme();
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Section 3: Profile & Authentication
          _buildSectionHeader(context, 'Account Settings'),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.person_outline_rounded, color: theme.primaryColor),
                  title: const Text('Current Profile Name'),
                  subtitle: Text(authProvider.currentUserName),
                  trailing: const Icon(Icons.edit, size: 16),
                  onTap: () {
                    if (authProvider.isGuest) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please log in to edit your profile.')),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Profile editing coming soon.')),
                      );
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                  title: Text(
                    authProvider.isGuest ? 'Log In / Sign Up' : 'Log Out Account',
                    style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(authProvider.isGuest ? 'Access orders and hosting portals' : 'Safely exit current active account session'),
                  onTap: () {
                    if (authProvider.isGuest) {
                      Navigator.pushNamed(context, '/login');
                    } else {
                      Provider.of<BookingsProvider>(context, listen: false).clearSubscriptions();
                      authProvider.logout();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Successfully logged out!')),
                      );
                      Navigator.pushReplacementNamed(context, '/home');
                    }
                  },
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 48),
          
          // App Details Footer
          Center(
            child: Column(
              children: [
                Icon(Icons.home_work_rounded, size: 28, color: Colors.grey[400]),
                const SizedBox(height: 4),
                const Text(
                  'LuxeHaven v1.0.0',
                  style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const Text(
                  'Built with Flutter, Provider & Firebase',
                  style: TextStyle(color: Colors.grey, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, bottom: 8.0),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).primaryColor,
          letterSpacing: 1.0,
        ),
      ),
    );
  }


}
