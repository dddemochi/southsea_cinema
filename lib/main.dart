import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/views/basket_screen.dart';
import 'package:southsea_cinema/views/settings_screen.dart';

void main() {
  runApp(const SouthseaCinemaApp());
}

class SouthseaCinemaApp extends StatefulWidget {
  const SouthseaCinemaApp({super.key});

  @override
  State<SouthseaCinemaApp> createState() => _SouthseaCinemaAppState();
}

class _SouthseaCinemaAppState extends State<SouthseaCinemaApp> {
  ThemeMode _themeMode = ThemeMode.dark;
  int _themeModeRevision = 0;
  String _themePreferenceErrorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    final int revision = _themeModeRevision;
    try {
      final SharedPreferencesAsync preferences = SharedPreferencesAsync();
      final bool? useLightMode = await preferences.getBool(prefLightMode);
      if (!mounted || revision != _themeModeRevision) {
        return;
      }

      setState(() {
        _themeMode = useLightMode == true ? ThemeMode.light : ThemeMode.dark;
      });
    } catch (error) {
      if (!mounted || revision != _themeModeRevision) {
        return;
      }
      setState(() {
        _themePreferenceErrorMessage =
            'Could not load theme preference: $error';
      });
    }
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    _themeModeRevision++;
    setState(() {
      _themeMode = mode;
    });

    final SharedPreferencesAsync preferences = SharedPreferencesAsync();
    await preferences.setBool(prefLightMode, mode == ThemeMode.light);
  }

  ThemeData _buildDarkTheme() {
    final ThemeData baseTheme = ThemeData.dark();
    return baseTheme.copyWith(
      colorScheme: baseTheme.colorScheme.copyWith(
        primary: cinemaBrand,
        secondary: cinemaBrandLight,
        surface: cinemaSurface,
        onPrimary: Colors.black,
        onSurface: cinemaFontWhite,
      ),
      scaffoldBackgroundColor: cinemaBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: cinemaSurface,
        foregroundColor: cinemaFontWhite,
        iconTheme: IconThemeData(color: cinemaBrand),
        elevation: 0,
      ),
    );
  }

  ThemeData _buildLightTheme() {
    final ThemeData baseTheme = ThemeData.light();
    return baseTheme.copyWith(
      colorScheme: baseTheme.colorScheme.copyWith(
        primary: cinemaBrandOnLight,
        secondary: cinemaBrandDark,
        surface: Colors.white,
        onPrimary: Colors.white,
      ),
      scaffoldBackgroundColor: const Color(0xFFF6F8FB),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF1B1E28),
        iconTheme: IconThemeData(color: cinemaBrandOnLight),
        elevation: 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appTitle,
      debugShowCheckedModeBanner: false,
      theme: _buildLightTheme(),
      darkTheme: _buildDarkTheme(),
      themeMode: _themeMode,
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeView(),
        '/basket': (BuildContext context) => const BasketScreen(),
        '/settings': (BuildContext context) => SettingsScreen(
              onThemeModeChanged: _setThemeMode,
              initialThemePreferenceError: _themePreferenceErrorMessage,
            ),
        // '/listing': (context) => const MovieListing(),
      },
    );
  }
}
