import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Themes & Providers
import 'core/theme/app_theme.dart';
import 'providers/theme_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/listings_provider.dart';
import 'providers/bookings_provider.dart';

// Screens
import 'screens/splash/splash_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/listing/listing_details_screen.dart';
import 'screens/booking/my_orders_screen.dart';
import 'screens/owner/my_listings_screen.dart';
import 'screens/owner/create_listing_screen.dart';
import 'screens/owner/edit_listing_screen.dart';
import 'screens/owner/requests_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ListingsProvider()),
        ChangeNotifierProvider(create: (_) => BookingsProvider()),
      ],
      child: const LuxeHavenApp(),
    ),
  );
}

class LuxeHavenApp extends StatelessWidget {
  const LuxeHavenApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'LuxeHaven',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/home': (context) => const HomeScreen(),
        '/listing-details': (context) => const ListingDetailsScreen(),
        '/my-orders': (context) => const MyOrdersScreen(),
        '/my-listings': (context) => const MyListingsScreen(),
        '/create-listing': (context) => const CreateListingScreen(),
        '/edit-listing': (context) => const EditListingScreen(),
        '/requests': (context) => const RequestsScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
      },
    );
  }
}
