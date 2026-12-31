import 'package:flutter/material.dart';
import 'screens/auth_screen.dart';
import 'screens/flashcards_screen.dart';
import 'screens/home_screen.dart';
import 'screens/lessons_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/splash_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const SentoraApp());
}

class SentoraApp extends StatefulWidget {
  const SentoraApp({super.key});

  @override
  State<SentoraApp> createState() => _SentoraAppState();
}

class _SentoraAppState extends State<SentoraApp> {
  final AppState _appState = AppState();
  int _currentIndex = 0;
  bool _showSplash = true;
  bool _showOnboarding = true;

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _appState,
      builder: (context, _) {
        final screens = [
          HomeScreen(
            appState: _appState,
            onNavigateTab: (index) => setState(() => _currentIndex = index),
          ),
          LessonsScreen(appState: _appState),
          FlashcardsScreen(appState: _appState),
          ProgressScreen(appState: _appState),
          ProfileScreen(appState: _appState),
        ];

        Widget homeWidget;
        if (_showSplash) {
          homeWidget = SplashScreen(
            onFinished: () {
              if (mounted) {
                setState(() => _showSplash = false);
              }
            },
          );
        } else if (_showOnboarding) {
          homeWidget = OnboardingScreen(
            onComplete: () {
              if (mounted) {
                setState(() => _showOnboarding = false);
              }
            },
          );
        } else if (!_appState.isAuthenticated) {
          homeWidget = AuthScreen(appState: _appState);
        } else {
          homeWidget = Scaffold(
            body: IndexedStack(
              index: _currentIndex,
              children: screens,
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: (index) {
                setState(() => _currentIndex = index);
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book_rounded),
                  label: 'Learn',
                ),
                NavigationDestination(
                  icon: Icon(Icons.style_outlined),
                  selectedIcon: Icon(Icons.style_rounded),
                  label: 'Practice',
                ),
                NavigationDestination(
                  icon: Icon(Icons.bar_chart_outlined),
                  selectedIcon: Icon(Icons.bar_chart_rounded),
                  label: 'Progress',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: 'Profile',
                ),
              ],
            ),
          );
        }

        return MaterialApp(
          title: 'Sentora',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme(),
          darkTheme: AppTheme.darkTheme(),
          themeMode: _appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: homeWidget,
        );
      },
    );
  }
}
