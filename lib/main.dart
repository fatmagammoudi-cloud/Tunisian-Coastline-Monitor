import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart';

import 'providers/theme_provider.dart';
import 'providers/coastal_data_provider.dart';
import 'providers/notification_provider.dart';
import 'responsive_home_page.dart';

/// Main entry point for the Tunisian Coastline Monitor application
/// This app provides real-time monitoring of coastal sites with risk levels,
/// statistics, and notifications
void main() async {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to portrait only on mobile platforms.
  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS)) {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }
  runApp(const CoastlineMonitorApp());
}

/// Root widget of the application
/// Sets up the Provider state management and theme configuration
class CoastlineMonitorApp extends StatelessWidget {
  const CoastlineMonitorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Theme provider for light/dark mode management
        ChangeNotifierProvider(create: (_) => ThemeProvider()),

        // Coastal data provider for managing site information
        ChangeNotifierProvider(create: (_) => CoastalDataProvider()),

        // Notification provider for managing alerts
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Tunisian Coastline Monitor',
            debugShowCheckedModeBanner: false,

            // Apply theme based on user preference
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue,
                brightness: Brightness.light,
              ),
              appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
              cardTheme: const CardThemeData(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
              ),
            ),

            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue,
                brightness: Brightness.dark,
              ),
              appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
              cardTheme: const CardThemeData(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
              ),
            ),

            // Use system theme mode by default
            themeMode: themeProvider.themeMode,

            // Set home screen
            home: const ResponsiveHomePage(),
          );
        },
      ),
    );
  }
}
