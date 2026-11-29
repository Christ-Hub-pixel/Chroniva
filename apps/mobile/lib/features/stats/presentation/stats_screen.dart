import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/chroniva_colors.dart';
import '../../focus/presentation/focus_ai_screen.dart';
import '../../workspace/application/chroniva_controller.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  String _period = 'Semaine';

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(chronivaProvider);
    final weeklyBars = [
      ('Lun', 0.55, 0.40),
      ('Mar', 0.75, 0.65),
      ('Mer', 0.45, 0.35),
      ('Jeu', 0.95, 0.85),
      ('Ven', 0.65, 0.50),
      ('Sam', 0.30, 0.25),
      ('Dim', 0.20, 0.20),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiques', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const FocusAiScreen()),
            ),
            icon: const Icon(Icons.auto_awesome_rounded, size: 17, color: ChronivaColors.accentViolet),
            label: const Text('Focus & IA', style: TextStyle(color: ChronivaColors.accentViolet)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Jour', label: Text('Jour')),
              ButtonSegment(value: 'Semaine', label: Text('Semaine')),
              ButtonSegment(value: 'Mois', label: Text('Mois')),
            ],
            selected: {_period},
            onSelectionChanged: (s) => setState(() => _period = s.first),
          ),
          const SizedBox(height: 16),

          // Grille KPI 2x2
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.45,
            children: [
              _KpiCard(
                label: 'Tâches terminées',
                value: '${state.completedTasksCount}',
                badge: '${state.tasks.length} total',
                color: ChronivaColors.primaryBlue,
              ),
              _KpiCard(
                label: 'Temps Focus',
                value: state.formattedFocusToday,
                badge: 'Pomodoro',
                color: ChronivaColors.accentViolet,
              ),
              _KpiCard(
                label: 'Habitudes',
                value: '${state.habitsCompletionPercent}%',
                badge: '${state.habits.length} suivies',
                color: ChronivaColors.success,
              ),
              _KpiCard(
                label: 'En retard',
                value: '${state.overdueTasksCount}',
                badge: state.overdueTasksCount == 0 ? 'À jour' : 'À traiter',
                color: state.overdueTasksCount == 0 ? ChronivaColors.success : ChronivaColors.danger,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Histogramme hebdomadaire Lun–Dim
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Activité de la semaine', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      Text('Tâches · Focus', style: TextStyle(fontSize: 11.5, color: ChronivaColors.muted)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 130,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: weeklyBars.map((bar) {
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  width: 10,
                                  height: 95 * bar.$2,
                                  decoration: BoxDecoration(
                                    color: ChronivaColors.primaryBlue,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Container(
                                  width: 10,
                                  height: 95 * bar.$3,
                                  decoration: BoxDecoration(
                                    color: ChronivaColors.accentViolet,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(bar.$1, style: const TextStyle(fontSize: 11, color: ChronivaColors.muted)),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Répartition par projet
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Temps par projet', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  _ProjectBar(name: 'Refonte Web', pct: 0.42, label: '42% · 6h 05m', color: ChronivaColors.primaryBlue),
                  const SizedBox(height: 10),
                  _ProjectBar(name: 'App Flutter', pct: 0.31, label: '31% · 4h 30m', color: ChronivaColors.accentViolet),
                  const SizedBox(height: 10),
                  _ProjectBar(name: 'Stratégie', pct: 0.17, label: '17% · 2h 28m', color: ChronivaColors.skyAccent),
                  const SizedBox(height: 10),
                  _ProjectBar(name: 'Personnel', pct: 0.10, label: '10% · 1h 27m', color: ChronivaColors.success),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String badge;
  final Color color;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.badge,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(label, style: const TextStyle(fontSize: 11.5, color: ChronivaColors.muted), overflow: TextOverflow.ellipsis),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(badge, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
                ),
              ],
            ),
            Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
          ],
        ),
      ),
    );
  }
}

class _ProjectBar extends StatelessWidget {
  final String name;
  final double pct;
  final String label;
  final Color color;

  const _ProjectBar({
    required this.name,
    required this.pct,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(name, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
            Text(label, style: const TextStyle(fontSize: 12, color: ChronivaColors.muted)),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 7,
            backgroundColor: color.withValues(alpha: 0.12),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}
