import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/chroniva_colors.dart';
import '../../workspace/application/chroniva_controller.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(chronivaProvider);
    final notifier = ref.read(chronivaProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          TextButton(
            onPressed: notifier.markAllNotificationsRead,
            child: const Text('Tout marquer lu'),
          ),
        ],
      ),
      body: state.notifications.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.notifications_none_rounded, size: 42, color: ChronivaColors.muted),
                    SizedBox(height: 10),
                    Text('Aucune notification', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    SizedBox(height: 4),
                    Text(
                      'Vos rappels de tâches, d’événements et de sessions Focus apparaîtront ici.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: ChronivaColors.muted),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: state.notifications.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, idx) {
          final n = state.notifications[idx];
          return Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: n.unread ? n.accent.withValues(alpha: 0.08) : Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: n.unread ? n.accent.withValues(alpha: 0.35) : ChronivaColors.borderLight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(n.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    Text(n.timeLabel, style: const TextStyle(fontSize: 11.5, color: ChronivaColors.muted)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(n.body, style: const TextStyle(fontSize: 12.5, color: ChronivaColors.muted)),
              ],
            ),
          );
        },
      ),
    );
  }
}
