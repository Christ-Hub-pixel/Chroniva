import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/chroniva_colors.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/planning/presentation/planning_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/stats/presentation/stats_screen.dart';
import '../features/tasks/presentation/tasks_screen.dart';
import '../features/workspace/application/chroniva_controller.dart';

class ChronivaShell extends ConsumerWidget {
  const ChronivaShell({super.key});

  static const _screens = [
    HomeScreen(),
    PlanningScreen(),
    TasksScreen(),
    StatsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(chronivaProvider.select((s) => s.currentTabIndex));
    final notifier = ref.read(chronivaProvider.notifier);

    return Scaffold(
      body: IndexedStack(index: index, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: notifier.setTab,
        indicatorColor: ChronivaColors.primaryBlue.withValues(alpha: 0.14),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: ChronivaColors.primaryBlue),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today_rounded, color: ChronivaColors.primaryBlue),
            label: 'Planning',
          ),
          NavigationDestination(
            icon: Icon(Icons.check_circle_outline_rounded),
            selectedIcon: Icon(Icons.check_circle_rounded, color: ChronivaColors.primaryBlue),
            label: 'Tâches',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded, color: ChronivaColors.primaryBlue),
            label: 'Stats',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: ChronivaColors.primaryBlue),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
