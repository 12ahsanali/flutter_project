import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/bookings_provider.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Drawer(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 24,
              bottom: 24,
              left: 20,
              right: 20,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                    : [const Color(0xFF4F46E5), const Color(0xFF6366F1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                 // Avatar on the right side
                CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.white,
                  child: Icon(
                    authProvider.isOwner
                        ? Icons.admin_panel_settings_rounded
                        : (authProvider.isUser ? Icons.person_rounded : Icons.person_outline_rounded),
                    size: 32,
                    color: theme.primaryColor,
                  ),
                ),
                
                const SizedBox(width: 16),

                // Name, Email, and Role Column on the left side
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        authProvider.currentUserName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        authProvider.isGuest ? 'Browse as guest' : authProvider.currentUserEmail,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 13,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      // Current Role Chip
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: _getRoleColor(authProvider.currentRole).withOpacity(0.35),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _getRoleColor(authProvider.currentRole),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          authProvider.currentRole.name.toUpperCase(),
                          style: TextStyle(
                            color: _getRoleColor(authProvider.currentRole),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Drawer Navigation List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(top: 12),
              children: [
                _buildDrawerItem(
                  
                  context: context,
                  icon: Icons.explore_rounded,
                  title: 'Explore Home',
                  route: '/home',
                ),
                if (!authProvider.isGuest) ...[
                  if (authProvider.isOwner) ...[
                    _buildDrawerItem(
                      context: context,
                      icon: Icons.add_business_rounded,
                      title: 'Create Listing',
                      route: '/create-listing',
                    ),
                    _buildDrawerItem(
                      context: context,
                      icon: Icons.holiday_village_rounded,
                      title: 'My Listings',
                      route: '/my-listings',
                    ),
                    _buildDrawerItem(
                      context: context,
                      icon: Icons.notifications_active_rounded,
                      title: 'Requests Management',
                      route: '/requests',
                    ),
                  ] else ...[
                    _buildDrawerItem(
                      context: context,
                      icon: Icons.receipt_long_rounded,
                      title: 'My Orders',
                      route: '/my-orders',
                    ),
                  ],
                ],
                _buildDrawerItem(
                  context: context,
                  icon: Icons.settings_rounded,
                  title: 'Settings & Theme',
                  route: '/settings',
                ),
              ],
            ),
          ),

          // Logout Item
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListTile(
              leading: Icon(
                authProvider.isGuest ? Icons.login_rounded : Icons.logout_rounded,
                color: Colors.redAccent,
              ),
              title: Text(
                authProvider.isGuest ? 'Login / Sign Up' : 'Logout',
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              onTap: () {
                Navigator.pop(context); // Close Drawer
                if (authProvider.isGuest) {
                  Navigator.pushNamed(context, '/login');
                } else {
                  Provider.of<BookingsProvider>(context, listen: false).clearSubscriptions();
                  authProvider.logout();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Logged out successfully.')),
                  );
                  Navigator.pushReplacementNamed(context, '/home');
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.guest:
        return Colors.grey;
      case UserRole.user:
        return Colors.green;
      case UserRole.owner:
        return Colors.orange;
    }
  }

  Widget _buildDrawerItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String route,
  }) {
    final currentRoute = ModalRoute.of(context)?.settings.name;
    final isSelected = currentRoute == route;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? theme.primaryColor : null,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? theme.primaryColor : null,
          ),
        ),
        selected: isSelected,
        selectedTileColor: theme.primaryColor.withOpacity(0.08),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: () {
          Navigator.pop(context); // Close drawer
          if (currentRoute != route) {
            Navigator.pushNamed(context, route);
          }
        },
      ),
    );
  }
}
