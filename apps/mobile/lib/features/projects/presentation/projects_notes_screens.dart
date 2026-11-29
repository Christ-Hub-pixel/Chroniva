import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/chroniva_colors.dart';
import '../../workspace/application/chroniva_controller.dart';

class ProjectsGoalsScreen extends ConsumerWidget {
  const ProjectsGoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(chronivaProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Projets & Objectifs', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          TextButton(
            onPressed: () {
              final ctrl = TextEditingController();
              showDialog<void>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Nouveau projet', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  content: TextField(
                    controller: ctrl,
                    autofocus: true,
                    decoration: const InputDecoration(hintText: 'Nom du projet'),
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
                    ElevatedButton(
                      onPressed: () {
                        if (ctrl.text.trim().isNotEmpty) {
                          ref.read(chronivaProvider.notifier).addProject(
                                name: ctrl.text.trim(),
                                dueDate: 'À définir',
                              );
                        }
                        Navigator.pop(ctx);
                      },
                      child: const Text('Créer'),
                    ),
                  ],
                ),
              );
            },
            child: const Text('+ Projet'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Projets actifs', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (state.projects.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Text(
                  'Aucun projet créé. Appuyez sur « + Projet » pour démarrer votre premier projet.',
                  style: TextStyle(fontSize: 13, color: ChronivaColors.muted),
                ),
              ),
            )
          else
            ...state.projects.map((p) {
            final extraDone = state.tasks.where((t) => t.projectTag == p.tag && t.completed).length;
            final extraTotal = state.tasks.where((t) => t.projectTag == p.tag).length;
            final done = p.baseCompleted + extraDone;
            final total = p.baseTotal + extraTotal;
            final ratio = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(p.tag, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.color)),
                          Text('Échéance : ${p.dueDate}', style: const TextStyle(fontSize: 11.5, color: ChronivaColors.muted)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(p.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('$done/$total tâches terminées', style: const TextStyle(fontSize: 12, color: ChronivaColors.muted)),
                          Text('${(ratio * 100).round()}%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.color)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 7,
                          backgroundColor: p.color.withValues(alpha: 0.12),
                          valueColor: AlwaysStoppedAnimation(p.color),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 14),
          const Text('Objectifs (OKRs)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (state.goals.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Text(
                  'Aucun objectif défini pour le moment.',
                  style: TextStyle(fontSize: 13, color: ChronivaColors.muted),
                ),
              ),
            )
          else
            ...state.goals.map(
            (g) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(g.category, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: ChronivaColors.accentViolet)),
                          Text(g.dueDate, style: const TextStyle(fontSize: 11.5, color: ChronivaColors.muted)),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(g.title, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${g.current} / ${g.target} ${g.unit}', style: const TextStyle(fontSize: 12, color: ChronivaColors.muted)),
                          Text('${(g.progress * 100).round()}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ChronivaColors.primaryBlue)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: g.progress,
                          minHeight: 7,
                          backgroundColor: ChronivaColors.primaryBlue.withValues(alpha: 0.12),
                          valueColor: const AlwaysStoppedAnimation(ChronivaColors.primaryBlue),
                        ),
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

class NotesScreen extends ConsumerWidget {
  const NotesScreen({super.key});

  void _showAddNoteSheet(BuildContext context, WidgetRef ref) {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Nouvelle note', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Titre')),
            const SizedBox(height: 10),
            TextField(controller: bodyCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Contenu')),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: () {
                if (titleCtrl.text.trim().isNotEmpty) {
                  ref.read(chronivaProvider.notifier).addNote(
                        title: titleCtrl.text.trim(),
                        excerpt: bodyCtrl.text.trim().isEmpty ? 'Note rapide Chroniva.' : bodyCtrl.text.trim(),
                        projectTag: '#Refonte Web',
                      );
                }
                Navigator.pop(ctx);
              },
              child: const Text('Enregistrer la note'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(chronivaProvider);
    final notifier = ref.read(chronivaProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Mes notes', style: TextStyle(fontWeight: FontWeight.w800))),
      floatingActionButton: FloatingActionButton(
        heroTag: 'notes_fab',
        onPressed: () => _showAddNoteSheet(context, ref),
        backgroundColor: ChronivaColors.primaryBlue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.edit_rounded),
      ),
      body: state.notes.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.note_alt_outlined, size: 40, color: ChronivaColors.muted),
                    SizedBox(height: 10),
                    Text('Aucune note enregistrée', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    SizedBox(height: 4),
                    Text(
                      'Appuyez sur le bouton crayon pour créer votre première note.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: ChronivaColors.muted),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
        itemCount: state.notes.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, idx) {
          final n = state.notes[idx];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(n.projectTag, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: ChronivaColors.primaryBlue)),
                      Row(
                        children: [
                          Text(n.updatedLabel, style: const TextStyle(fontSize: 11, color: ChronivaColors.muted)),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: () => notifier.togglePinNote(n.id),
                            icon: Icon(
                              n.pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                              size: 18,
                              color: n.pinned ? ChronivaColors.warning : ChronivaColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Text(n.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(n.excerpt, style: const TextStyle(fontSize: 12.5, color: ChronivaColors.muted, height: 1.4)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
