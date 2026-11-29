import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/chroniva_colors.dart';
import '../../workspace/application/chroniva_controller.dart';

class PlanningScreen extends ConsumerStatefulWidget {
  const PlanningScreen({super.key});

  @override
  ConsumerState<PlanningScreen> createState() => _PlanningScreenState();
}

class _PlanningScreenState extends ConsumerState<PlanningScreen> {
  int _selectedDayIndex = 1; // Mar 28
  bool _monthView = false;

  static const _days = [
    ('Lun', '27'),
    ('Mar', '28'),
    ('Mer', '29'),
    ('Jeu', '30'),
    ('Ven', '31'),
    ('Sam', '1'),
    ('Dim', '2'),
  ];

  void _showAddEventSheet() {
    final titleCtrl = TextEditingController();
    String category = 'Focus';
    int startHour = 17;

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
              const Text('Nouvel événement', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Titre de l’événement', hintText: 'Ex : Session Deep Work Flutter'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: category,
                      decoration: const InputDecoration(labelText: 'Catégorie'),
                      items: const [
                        DropdownMenuItem(value: 'Focus', child: Text('Focus')),
                        DropdownMenuItem(value: 'Projet', child: Text('Projet')),
                        DropdownMenuItem(value: 'Réunion', child: Text('Réunion')),
                        DropdownMenuItem(value: 'Santé', child: Text('Santé')),
                      ],
                      onChanged: (v) => setModalState(() => category = v ?? 'Focus'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: startHour,
                      decoration: const InputDecoration(labelText: 'Heure début'),
                      items: [8, 9, 10, 11, 14, 15, 16, 17, 18]
                          .map((h) => DropdownMenuItem(value: h, child: Text('${h.toString().padLeft(2, '0')}:00')))
                          .toList(),
                      onChanged: (v) => setModalState(() => startHour = v ?? 17),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () {
                  final text = titleCtrl.text.trim();
                  if (text.isNotEmpty) {
                    ref.read(chronivaProvider.notifier).addEvent(
                          title: text,
                          category: category,
                          startHour: startHour,
                          endHour: startHour + 1,
                        );
                  }
                  Navigator.pop(ctx);
                },
                child: const Text('Ajouter au planning'),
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Janvier 2026', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Jour', style: TextStyle(fontSize: 12))),
                ButtonSegment(value: true, label: Text('Mois', style: TextStyle(fontSize: 12))),
              ],
              selected: {_monthView},
              onSelectionChanged: (s) => setState(() => _monthView = s.first),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'planning_fab',
        onPressed: _showAddEventSheet,
        backgroundColor: ChronivaColors.primaryBlue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_rounded),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 88),
        children: [
          // Bandeau semaine horizontal
          SizedBox(
            height: 70,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _days.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, idx) {
                final active = idx == _selectedDayIndex;
                return GestureDetector(
                  onTap: () => setState(() => _selectedDayIndex = idx),
                  child: Container(
                    width: 52,
                    decoration: BoxDecoration(
                      color: active ? ChronivaColors.primaryBlue : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: active ? ChronivaColors.primaryBlue : ChronivaColors.borderLight,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _days[idx].$1,
                          style: TextStyle(
                            fontSize: 11,
                            color: active ? Colors.white70 : ChronivaColors.muted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _days[idx].$2,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: active ? Colors.white : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),

          // Alerte conflit horaire interactive
          if (state.hasScheduleConflict)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: ChronivaColors.warning.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: ChronivaColors.warning.withValues(alpha: 0.5)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: ChronivaColors.warning, size: 20),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      '1 chevauchement détecté à 14h30',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                    ),
                  ),
                  TextButton(
                    onPressed: notifier.resolveScheduleConflict,
                    child: const Text('Résoudre'),
                  ),
                ],
              ),
            ),

          if (_monthView)
            Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 4,
                  ),
                  itemCount: 31,
                  itemBuilder: (_, idx) {
                    final day = idx + 1;
                    final isToday = day == 28;
                    return Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isToday ? ChronivaColors.primaryBlue : null,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$day',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                          color: isToday ? Colors.white : null,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

          // Timeline des événements
          if (state.events.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(Icons.event_available_rounded, size: 36, color: ChronivaColors.primaryBlue),
                    const SizedBox(height: 10),
                    const Text('Votre journée est libre', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    const Text(
                      'Appuyez sur le bouton + pour planifier votre premier créneau ou bloc Focus.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12.5, color: ChronivaColors.muted),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: _showAddEventSheet,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Planifier un créneau'),
                    ),
                  ],
                ),
              ),
            )
          else
            ...state.events.map(
            (ev) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: ev.accentColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border(
                  left: BorderSide(color: ev.accentColor, width: 4),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ev.timeRange,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: ev.accentColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          ev.title,
                          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          ev.subtitle,
                          style: const TextStyle(fontSize: 12, color: ChronivaColors.muted),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: ev.accentColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      ev.category,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: ev.accentColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
