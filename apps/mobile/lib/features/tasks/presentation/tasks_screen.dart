import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/chroniva_colors.dart';
import '../../focus/presentation/focus_ai_screen.dart';
import '../../projects/presentation/projects_notes_screens.dart';
import '../../workspace/application/chroniva_controller.dart';
import '../../workspace/domain/chroniva_models.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  String _filter = 'Toutes';
  String _query = '';

  void _showAddTaskSheet() {
    final titleCtrl = TextEditingController();
    TaskPriority priority = TaskPriority.normale;
    String project = '#Refonte Web';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Nouvelle tâche', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              TextField(
                controller: titleCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Titre',
                  hintText: 'Ex : Connecter Supabase Auth',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<TaskPriority>(
                      initialValue: priority,
                      decoration: const InputDecoration(labelText: 'Priorité'),
                      items: TaskPriority.values
                          .map((p) => DropdownMenuItem(value: p, child: Text(p.label)))
                          .toList(),
                      onChanged: (v) => setModalState(() => priority = v ?? TaskPriority.normale),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: project,
                      decoration: const InputDecoration(labelText: 'Projet'),
                      items: const [
                        DropdownMenuItem(value: '#Refonte Web', child: Text('#Refonte Web')),
                        DropdownMenuItem(value: '#App Flutter', child: Text('#App Flutter')),
                        DropdownMenuItem(value: '#Stratégie', child: Text('#Stratégie')),
                      ],
                      onChanged: (v) => setModalState(() => project = v ?? '#Refonte Web'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () {
                  final text = titleCtrl.text.trim();
                  if (text.isNotEmpty) {
                    ref.read(chronivaProvider.notifier).addTask(
                          title: text,
                          priority: priority,
                          projectTag: project,
                        );
                  }
                  Navigator.pop(ctx);
                },
                child: const Text('Créer la tâche'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(chronivaProvider);
    final notifier = ref.read(chronivaProvider.notifier);

    final filtered = state.tasks.where((t) {
      if (_query.isNotEmpty && !t.title.toLowerCase().contains(_query.toLowerCase())) {
        return false;
      }
      return switch (_filter) {
        "Aujourd'hui" => t.isToday && !t.completed,
        'En retard' => t.isOverdue && !t.completed,
        'Terminées' => t.completed,
        _ => true,
      };
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes tâches', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ProjectsGoalsScreen()),
            ),
            icon: const Icon(Icons.folder_outlined, size: 18),
            label: const Text('Projets'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'tasks_fab',
        onPressed: _showAddTaskSheet,
        backgroundColor: ChronivaColors.primaryBlue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_rounded),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        children: [
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(
              hintText: 'Rechercher une tâche...',
              prefixIcon: Icon(Icons.search_rounded, size: 20),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['Toutes', "Aujourd'hui", 'En retard', 'Terminées'].map((chip) {
                final active = _filter == chip;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(chip),
                    selected: active,
                    selectedColor: ChronivaColors.primaryBlue,
                    labelStyle: TextStyle(
                      color: active ? Colors.white : null,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    onSelected: (_) => setState(() => _filter = chip),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          // Mini bandeau Projets actifs
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: ChronivaColors.lightBlueTint.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.folder_special_rounded, color: ChronivaColors.primaryBlue, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Projets actifs : ${state.projects.length}/3 (Free) · Illimité en Plus/Pro',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: ChronivaColors.midnight),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (filtered.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(Icons.checklist_rounded, size: 36, color: ChronivaColors.primaryBlue),
                    const SizedBox(height: 10),
                    const Text('Aucune tâche pour le moment', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    const Text(
                      'Créez votre première tâche pour organiser votre journée.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12.5, color: ChronivaColors.muted),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: _showAddTaskSheet,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Nouvelle tâche'),
                    ),
                  ],
                ),
              ),
            )
          else
            ...filtered.map(
            (task) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => TaskDetailScreen(taskId: task.id)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: task.completed,
                          shape: const CircleBorder(),
                          activeColor: ChronivaColors.primaryBlue,
                          onChanged: (_) => notifier.toggleTask(task.id),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task.title,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  decoration: task.completed ? TextDecoration.lineThrough : null,
                                  color: task.completed ? ChronivaColors.muted : null,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  _Badge(label: task.priority.label, color: task.priority.color),
                                  Text(task.projectTag, style: const TextStyle(fontSize: 11.5, color: ChronivaColors.primaryBlue, fontWeight: FontWeight.w600)),
                                  Text(
                                    task.dueLabel,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: task.isOverdue && !task.completed
                                          ? ChronivaColors.danger
                                          : ChronivaColors.muted,
                                    ),
                                  ),
                                  if (task.subtasks.isNotEmpty)
                                    Text(
                                      '${task.completedSubtasks}/${task.subtasks.length} sous-tâches',
                                      style: const TextStyle(fontSize: 11, color: ChronivaColors.muted),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: ChronivaColors.muted),
                      ],
                    ),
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

class TaskDetailScreen extends ConsumerWidget {
  final String taskId;
  const TaskDetailScreen({super.key, required this.taskId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(chronivaProvider);
    final notifier = ref.read(chronivaProvider.notifier);
    final task = state.tasks.firstWhere((t) => t.id == taskId);

    return Scaffold(
      appBar: AppBar(title: const Text('Détail de la tâche')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _Badge(label: 'Priorité ${task.priority.label}', color: task.priority.color),
                      _Badge(label: task.projectTag, color: ChronivaColors.primaryBlue),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(task.title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                  if (task.description.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(task.description, style: const TextStyle(fontSize: 13, color: ChronivaColors.muted, height: 1.45)),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(child: _MetaBox(label: 'Échéance', value: task.dueLabel)),
                      const SizedBox(width: 10),
                      Expanded(child: _MetaBox(label: 'Durée estimée', value: '${task.estimatedMinutes} min')),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (task.subtasks.isNotEmpty) ...[
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sous-tâches (${task.completedSubtasks}/${task.subtasks.length})',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    ...task.subtasks.map(
                      (s) => CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: s.done,
                        activeColor: ChronivaColors.success,
                        title: Text(
                          s.title,
                          style: TextStyle(
                            fontSize: 13.5,
                            decoration: s.done ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        onChanged: (_) => notifier.toggleSubtask(task.id, s.id),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: () {
              notifier.startFocusForTask(task.title);
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const FocusAiScreen()),
              );
            },
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Lancer une session Focus (25 min)'),
            style: ElevatedButton.styleFrom(
              backgroundColor: ChronivaColors.accentViolet,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
    );
  }
}

class _MetaBox extends StatelessWidget {
  final String label;
  final String value;
  const _MetaBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: ChronivaColors.muted)),
          const SizedBox(height: 3),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
