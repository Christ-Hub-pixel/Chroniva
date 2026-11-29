import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/chroniva_shell.dart';
import 'core/theme/chroniva_theme.dart';
import 'features/auth/presentation/auth_onboarding_screens.dart';
import 'features/workspace/application/chroniva_controller.dart';

void main() {
  runApp(const ProviderScope(child: ChronivaApp()));
}

class ChronivaApp extends ConsumerWidget {
  const ChronivaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(chronivaProvider);

    Widget home;
    if (state.isInitializing) {
      home = const SplashLoadingScreen();
    } else if (!state.isAuthenticated) {
      home = const WelcomeSplashScreen();
    } else if (!state.onboardingCompleted) {
      home = const OnboardingScreen();
    } else {
      home = const ChronivaShell();
    }

    return MaterialApp(
      title: 'Chroniva',
      debugShowCheckedModeBanner: false,
      theme: ChronivaTheme.light(),
      darkTheme: ChronivaTheme.dark(),
      themeMode: state.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: home,
    );
  }
}
