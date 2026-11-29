import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/chroniva_colors.dart';
import '../../focus/presentation/focus_ai_screen.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../../projects/presentation/projects_notes_screens.dart';
import '../../workspace/application/chroniva_controller.dart';
import '../../workspace/domain/chroniva_models.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(chronivaProvider);
    final notifier = ref.read(chronivaProvider.notifier);
    final percent = (state.dailyProgress * 100).round();
    final priorityTasks = state.tasks.where((t) => !t.completed).take(3).toList();

    final firstName = state.userName.trim().isEmpty ? '' : ' ${state.userName.trim().split(' ').first}';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bonjour$firstName',
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            const Text(
              'Votre espace Chroniva · UTC+0',
              style: TextStyle(fontSize: 12, color: ChronivaColors.muted),
            ),
          ],
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                ),
                icon: const Icon(Icons.notifications_none_rounded),
              ),
              if (state.unreadNotificationsCount > 0)
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: ChronivaColors.danger,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // 1. Carte héroïque Midnight
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: ChronivaColors.midnight,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: ChronivaColors.midnight.withValues(alpha: 0.22),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Flexible(
                      child: Text(
                        'Progression du jour',
                        style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 13, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: ChronivaColors.success.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'Synchronisé',
                        style: TextStyle(color: Color(0xFF4ADE80), fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '$percent%',
                      style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${state.completedTasksCount}/${state.tasks.length} tâches · ${state.formattedFocusToday} Focus',
                        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    height: 8,
                    color: Colors.white.withValues(alpha: 0.12),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: state.dailyProgress.clamp(0.05, 1.0),
                      child: Container(
                        decoration: const BoxDecoration(gradient: ChronivaColors.brandGradient),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 2. Raccourcis rapides modules (Focus/IA, Projets, Notes)
          Row(
            children: [
              Expanded(
                child: _QuickTile(
                  icon: Icons.hourglass_top_rounded,
                  label: 'Focus & IA',
                  color: ChronivaColors.accentViolet,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const FocusAiScreen()),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickTile(
                  icon: Icons.folder_special_rounded,
                  label: 'Projets',
                  color: ChronivaColors.primaryBlue,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ProjectsGoalsScreen()),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickTile(
                  icon: Icons.edit_note_rounded,
                  label: 'Notes',
                  color: ChronivaColors.success,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const NotesScreen()),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 3. Prochain créneau Focus
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ChronivaColors.accentViolet.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: ChronivaColors.accentViolet.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '10:00 – 12:15 · FOCUS PROFOND',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: ChronivaColors.accentViolet,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        state.activeFocusTaskTitle,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Cycle Pomodoro 25 min · Zéro distraction',
                        style: TextStyle(fontSize: 12, color: ChronivaColors.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const FocusAiScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ChronivaColors.accentViolet,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  ),
                  child: const Text('Focus'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 4. Tâches prioritaires
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: Text(
                  'Tâches prioritaires',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: () => notifier.setTab(2),
                child: const Text('Tout voir'),
              ),
            ],
          ),
          if (priorityTasks.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    const Icon(Icons.task_alt_rounded, color: ChronivaColors.primaryBlue, size: 22),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Aucune tâche en cours. Ajoutez votre première tâche pour démarrer.',
                        style: TextStyle(fontSize: 13, color: ChronivaColors.muted),
                      ),
                    ),
                    TextButton(
                      onPressed: () => notifier.setTab(2),
                      child: const Text('Créer'),
                    ),
                  ],
                ),
              ),
            )
          else
            ...priorityTasks.map(
              (t) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    leading: Checkbox(
                      value: t.completed,
                      shape: const CircleBorder(),
                      activeColor: ChronivaColors.primaryBlue,
                      onChanged: (_) => notifier.toggleTask(t.id),
                    ),
                    title: Text(
                      t.title,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${t.projectTag} · ${t.dueLabel}',
                      style: const TextStyle(fontSize: 12, color: ChronivaColors.muted),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: t.priority.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        t.priority.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: t.priority.color,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

          const SizedBox(height: 14),

          // 5. Habitudes du jour
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: Text(
                  'Habitudes du jour',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: () {
                  final ctrl = TextEditingController();
                  showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Nouvelle habitude', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                      content: TextField(
                        controller: ctrl,
                        autofocus: true,
                        decoration: const InputDecoration(hintText: 'Ex : Lecture 20 min'),
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
                        ElevatedButton(
                          onPressed: () {
                            if (ctrl.text.trim().isNotEmpty) {
                              notifier.addHabit(ctrl.text.trim(), 'Tous les jours');
                            }
                            Navigator.pop(ctx);
                          },
                          child: const Text('Ajouter'),
                        ),
                      ],
                    ),
                  );
                },
                child: const Text('+ Ajouter'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (state.habits.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Aucune habitude enregistrée. Ajoutez une routine quotidienne pour suivre vos séries.',
                  style: TextStyle(fontSize: 13, color: ChronivaColors.muted),
                ),
              ),
            )
          else
            ...state.habits.map(
            (h) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => notifier.toggleHabit(h.id),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: h.completedToday
                        ? ChronivaColors.success.withValues(alpha: 0.1)
                        : Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: h.completedToday
                          ? ChronivaColors.success.withValues(alpha: 0.4)
                          : ChronivaColors.borderLight,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: (h.completedToday ? ChronivaColors.success : ChronivaColors.primaryBlue)
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          h.icon,
                          size: 19,
                          color: h.completedToday ? ChronivaColors.success : ChronivaColors.primaryBlue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(h.title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                            Text('${h.schedule} · ${h.streakDays}j', style: const TextStyle(fontSize: 11.5, color: ChronivaColors.muted)),
                          ],
                        ),
                      ),
                      Icon(
                        h.completedToday ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                        color: h.completedToday ? ChronivaColors.success : ChronivaColors.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ChronivaColors.borderLight),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 5),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
