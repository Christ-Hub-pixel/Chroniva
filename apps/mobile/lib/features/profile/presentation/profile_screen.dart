import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/chroniva_colors.dart';
import '../../auth/presentation/auth_onboarding_screens.dart';
import '../../workspace/application/chroniva_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(chronivaProvider);
    final notifier = ref.read(chronivaProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil & Paramètres', style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // Carte profil
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: const BoxDecoration(
                      gradient: ChronivaColors.brandGradient,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(state.initials, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.userName.isEmpty ? 'Utilisateur Chroniva' : state.userName,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          state.userEmail.isEmpty ? 'Compte local' : state.userEmail,
                          style: const TextStyle(fontSize: 12.5, color: ChronivaColors.muted),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: ChronivaColors.accentViolet.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            state.planName,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: ChronivaColors.accentViolet),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Statut synchronisation hors-ligne
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: ChronivaColors.success.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: ChronivaColors.success.withValues(alpha: 0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.cloud_done_rounded, color: ChronivaColors.success, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Synchronisé à l’instant · Mode hors-ligne prêt',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: ChronivaColors.success),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Groupe Préférences
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Mode sombre', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  subtitle: const Text('Bascule thème clair / sombre Chroniva', style: TextStyle(fontSize: 12)),
                  value: state.isDarkMode,
                  activeThumbColor: ChronivaColors.primaryBlue,
                  onChanged: notifier.toggleDarkMode,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.face_retouching_natural_rounded),
                  title: const Text('Sécurité & Biométrie', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  subtitle: const Text('Autorisation Face ID / empreinte', style: TextStyle(fontSize: 12)),
                  value: state.faceIdEnabled,
                  activeThumbColor: ChronivaColors.primaryBlue,
                  onChanged: (v) async {
                    if (v) {
                      await showFaceIdConsentDialog(context, ref);
                    } else {
                      notifier.toggleFaceId(false);
                    }
                  },
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.language_rounded),
                  title: Text('Langue & Fuseau horaire', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  subtitle: Text('Français · UTC+0 (Abidjan / Londres)', style: TextStyle(fontSize: 12)),
                  trailing: Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Groupe Abonnement & Données
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.workspace_premium_rounded, color: ChronivaColors.accentViolet),
                  title: const Text('Gérer mon abonnement', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  subtitle: const Text('Google Play / Apple IAP · Restaurer les achats', style: TextStyle(fontSize: 12)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Abonnement Chroniva Pro actif jusqu’au 28 fév. 2026.')),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.download_rounded),
                  title: const Text('Exporter mes données (JSON/CSV)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  subtitle: const Text('Conforme RGPD · Vos données vous appartiennent', style: TextStyle(fontSize: 12)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Export JSON préparé (mode démo locale).')),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          OutlinedButton.icon(
            onPressed: notifier.logout,
            icon: const Icon(Icons.logout_rounded, color: ChronivaColors.danger),
            label: const Text('Se déconnecter', style: TextStyle(color: ChronivaColors.danger, fontWeight: FontWeight.w700)),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: BorderSide(color: ChronivaColors.danger.withValues(alpha: 0.4)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ],
      ),
    );
  }
}
