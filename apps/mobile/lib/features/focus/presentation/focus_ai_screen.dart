import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/chroniva_colors.dart';
import '../../workspace/application/chroniva_controller.dart';

class FocusAiScreen extends ConsumerWidget {
  const FocusAiScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(chronivaProvider);
    final notifier = ref.read(chronivaProvider.notifier);
    final progress = 1.0 - (state.focusSecondsRemaining / (25 * 60));

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Session Focus', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: ChronivaColors.accentViolet.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'PRO',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: ChronivaColors.accentViolet,
                ),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Carte centrale Pomodoro Midnight
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: ChronivaColors.midnight,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Text(
                  'Travail profond • Cycle 2/4',
                  style: TextStyle(color: Color(0xFF93C5FD), fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: 190,
                  height: 190,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 190,
                        height: 190,
                        child: CircularProgressIndicator(
                          value: progress.clamp(0.05, 1.0),
                          strokeWidth: 10,
                          backgroundColor: Colors.white.withValues(alpha: 0.1),
                          valueColor: const AlwaysStoppedAnimation(ChronivaColors.accentViolet),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            state.formattedFocusRemaining,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 40,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1,
                            ),
                          ),
                          const Text(
                            'RESTANT',
                            style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11, letterSpacing: 1.4),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    state.activeFocusTaskTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w500),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: notifier.toggleFocusTimer,
                      icon: Icon(state.isFocusRunning ? Icons.pause_rounded : Icons.play_arrow_rounded),
                      label: Text(state.isFocusRunning ? 'Pause' : 'Démarrer'),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: notifier.resetFocusTimer,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
                      ),
                      child: const Icon(Icons.refresh_rounded, size: 20),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: () {
                        notifier.completeFocusSession();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Session Focus enregistrée dans vos statistiques !')),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF4ADE80),
                        side: const BorderSide(color: Color(0xFF4ADE80)),
                      ),
                      child: const Text('Terminer'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Carte Assistant IA Chroniva Pro (avec confirmation obligatoire)
          if (!state.aiSuggestionDismissed)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: ChronivaColors.accentViolet.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.auto_awesome_rounded, color: ChronivaColors.accentViolet, size: 20),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Assistant IA Chroniva',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: ChronivaColors.accentViolet.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Confirmation requise',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: ChronivaColors.accentViolet),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    state.aiSuggestionApplied
                        ? '✓ Réorganisation appliquée : votre créneau Sync Design a été déplacé à 15h00 sans conflit (+1h30 de Focus protégé).'
                        : 'Surcharge détectée cet après-midi (chevauchement à 14h30). Je propose de décaler « Sync Équipe Design » à 15h00 pour préserver votre Focus.',
                    style: const TextStyle(fontSize: 13, color: ChronivaColors.muted, height: 1.45),
                  ),
                  if (!state.aiSuggestionApplied) ...[
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: notifier.resolveScheduleConflict,
                            style: ElevatedButton.styleFrom(backgroundColor: ChronivaColors.accentViolet),
                            child: const Text('Confirmer et appliquer'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton(
                          onPressed: notifier.dismissAiSuggestion,
                          child: const Text('Ignorer'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
