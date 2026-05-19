import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/listings_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/listing_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final listingsProvider = Provider.of<ListingsProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final filteredListings = listingsProvider.filteredListings;
    final categories = ['All', 'Villas', 'Apartments', 'Houses', 'Cabins', 'Unique'];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.home_work_rounded, color: theme.primaryColor, size: 24),
            const SizedBox(width: 8),
            Text(
              'LUXEHAVEN',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: isDark ? Colors.white : Colors.indigo.shade900,
              ),
            ),
          ],
        ),
        actions: [
          // Theme Toggle
          IconButton(
            icon: Icon(
              themeProvider.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
            onPressed: () {
              themeProvider.toggleTheme();
            },
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Hero text & Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Find your perfect stay',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Search Bar with Indigo shadow
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      onChanged: (val) => listingsProvider.updateSearchQuery(val),
                      decoration: InputDecoration(
                        hintText: 'Search by title, category, country...',
                        hintStyle: TextStyle(
                          color: isDark ? Colors.grey[500] : Colors.grey[400],
                          fontSize: 14,
                        ),
                        prefixIcon: Icon(Icons.search_rounded, color: theme.primaryColor),
                        suffixIcon: listingsProvider.searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 20),
                                onPressed: () {
                                  listingsProvider.updateSearchQuery('');
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Horizontal Categories Scroll
            SizedBox(
              height: 48,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                itemCount: categories.length,
                itemBuilder: (context, idx) {
                  final cat = categories[idx];
                  final isSelected = listingsProvider.selectedCategory.toLowerCase() == cat.toLowerCase() ||
                      (cat == 'All' && listingsProvider.selectedCategory == 'All');

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      labelStyle: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : (isDark ? Colors.grey[300] : Colors.grey[700]),
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      selectedColor: theme.primaryColor,
                      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.grey[200],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          listingsProvider.selectCategory(cat);
                        }
                      },
                    ),
                  );
                },
              ),
            ),
            
            const SizedBox(height: 12),

            // Listings Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Available Rentals',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${filteredListings.length} stays',
                    style: TextStyle(
                      color: theme.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Listings Feed
            Expanded(
              child: filteredListings.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.houseboat_outlined, size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 12),
                          const Text(
                            'No properties match your criteria.',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          const Text('Try resetting search query or categories'),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: filteredListings.length,
                      itemBuilder: (context, idx) {
                        final listing = filteredListings[idx];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: ListingCard(
                            listing: listing,
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                '/listing-details',
                                arguments: listing.id,
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context, authProvider),
    );
  }

  Widget _buildBottomNav(BuildContext context, AuthProvider authProvider) {
    final theme = Theme.of(context);
    
    // Dynamic navigation selection based on active role
    // Guest & User Tabs: 0: Explore, 1: My Orders, 2: Create Listing, 3: Settings
    // Owner Tabs: 0: Explore, 1: Requests, 2: Create Listing, 3: My Listings
    
    final int currentIndex = 0; // Explore is always item 0

    return BottomNavigationBar(
      currentIndex: currentIndex,
      type: BottomNavigationBarType.fixed,
      items: authProvider.isOwner
          ? const [
              BottomNavigationBarItem(
                icon: Icon(Icons.explore_rounded),
                label: 'Explore',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.notifications_active_rounded),
                label: 'Requests',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.add_circle_outline_rounded),
                label: 'Create',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.holiday_village_rounded),
                label: 'My Listings',
              ),
            ]
          : const [
              BottomNavigationBarItem(
                icon: Icon(Icons.explore_rounded),
                label: 'Explore',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.receipt_long_rounded),
                label: 'My Orders',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings_rounded),
                label: 'Settings',
              ),
            ],
      onTap: (index) {
        if (index == 0) return; // Already on Home

        if (authProvider.isOwner) {
          switch (index) {
            case 1:
              Navigator.pushNamed(context, '/requests');
              break;
            case 2:
              Navigator.pushNamed(context, '/create-listing');
              break;
            case 3:
              Navigator.pushNamed(context, '/my-listings');
              break;
          }
        } else {
          switch (index) {
            case 1:
              if (authProvider.isGuest) {
                _promptAuth(context);
              } else {
                Navigator.pushNamed(context, '/my-orders');
              }
              break;
            case 2:
              Navigator.pushNamed(context, '/settings');
              break;
          }
        }
      },
    );
  }

  void _promptAuth(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Authentication Required'),
        content: const Text('You need to log in to access this feature. Would you like to log in now?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pushNamed(context, '/login');
            },
            child: const Text('Log In'),
          ),
        ],
      ),
    );
  }
}
