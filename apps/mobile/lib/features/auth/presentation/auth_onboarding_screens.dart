import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/chroniva_colors.dart';
import '../../../core/widgets/chroniva_logo.dart';
import '../../workspace/application/chroniva_controller.dart';

/// 0. Page de chargement animée (Splash) au démarrage de l'application.
class SplashLoadingScreen extends StatefulWidget {
  const SplashLoadingScreen({super.key});

  @override
  State<SplashLoadingScreen> createState() => _SplashLoadingScreenState();
}

class _SplashLoadingScreenState extends State<SplashLoadingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    )..forward();
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.90, end: 1.0).animate(
      CurvedAnimation(parent: _anim, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChronivaColors.midnight,
      body: ChronivaBackdrop(
        midnightMode: true,
        child: SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _scale,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const ChronivaLogoBadge(size: 84),
                    const SizedBox(height: 20),
                    const Text(
                      'Chroniva',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Planifiez. Organisez. Avancez.',
                      style: TextStyle(
                        color: Color(0xFF93C5FD),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 36),
                    SizedBox(
                      width: 148,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          minHeight: 4,
                          backgroundColor: Colors.white.withValues(alpha: 0.12),
                          valueColor: const AlwaysStoppedAnimation(ChronivaColors.primaryBlue),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Demande explicite d'autorisation Face ID / biométrie avant utilisation.
Future<bool> showFaceIdConsentDialog(BuildContext context, WidgetRef ref) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Row(
        children: [
          Icon(Icons.face_retouching_natural_rounded, color: ChronivaColors.primaryBlue, size: 24),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Autoriser Face ID ?',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      content: const Text(
        'Souhaitez-vous activer la reconnaissance Face ID / biométrie pour sécuriser et accélérer vos prochaines connexions sur cet appareil ? Vous pourrez modifier ce choix à tout moment dans les paramètres.',
        style: TextStyle(fontSize: 13.5, height: 1.45, color: ChronivaColors.muted),
      ),
      actions: [
        TextButton(
          onPressed: () {
            ref.read(chronivaProvider.notifier).toggleFaceId(false);
            Navigator.of(ctx).pop(false);
          },
          child: const Text('Plus tard'),
        ),
        ElevatedButton(
          onPressed: () {
            ref.read(chronivaProvider.notifier).toggleFaceId(true);
            Navigator.of(ctx).pop(true);
          },
          child: const Text('Autoriser Face ID'),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// 1. Première page mobile : Écran de Bienvenue avec carrousel + dock fixe en bas.
class WelcomeSplashScreen extends StatefulWidget {
  const WelcomeSplashScreen({super.key});

  @override
  State<WelcomeSplashScreen> createState() => _WelcomeSplashScreenState();
}

class _WelcomeSplashScreenState extends State<WelcomeSplashScreen> {
  final _pageController = PageController();
  int _pageIndex = 0;

  static const _slides = [
    (
      icon: Icons.calendar_month_rounded,
      accent: ChronivaColors.primaryBlue,
      badge: 'PLANNING INTELLIGENT',
      title: 'Maîtrisez votre temps.\nAvancez avec clarté.',
      desc: 'Organisez vos journées, détectez les conflits horaires et protégez vos créneaux essentiels.',
    ),
    (
      icon: Icons.check_circle_rounded,
      accent: ChronivaColors.skyAccent,
      badge: 'ESPACE UNIFIÉ',
      title: 'Tâches, projets et\nhabitudes réunis.',
      desc: 'Fini les outils dispersés : suivez votre progression quotidienne et vos séries sans friction.',
    ),
    (
      icon: Icons.auto_awesome_rounded,
      accent: ChronivaColors.accentViolet,
      badge: 'MODE FOCUS & IA PRO',
      title: 'Concentrez-vous.\nL’IA vous assiste.',
      desc: 'Minuteur Pomodoro intégré et réorganisation intelligente — toujours avec votre confirmation.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChronivaColors.midnight,
      body: ChronivaBackdrop(
        midnightMode: true,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        ChronivaLogoBadge(size: 38),
                        SizedBox(width: 10),
                        Text(
                          'Chroniva',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                      ),
                      child: const Text(
                        'FR · v1.0',
                        style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _pageIndex = i),
                  itemBuilder: (_, idx) {
                    final s = _slides[idx];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 118,
                            height: 118,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: s.accent.withValues(alpha: 0.16),
                              border: Border.all(color: s.accent.withValues(alpha: 0.42), width: 1.5),
                            ),
                            child: Icon(s.icon, color: Colors.white, size: 50),
                          ),
                          const SizedBox(height: 28),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                            decoration: BoxDecoration(
                              color: s.accent.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              s.badge,
                              style: TextStyle(
                                color: s.accent == ChronivaColors.accentViolet
                                    ? const Color(0xFFC4B5FD)
                                    : const Color(0xFF93C5FD),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.9,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            s.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 27,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            s.desc,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 14,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (i) {
                  final active = i == _pageIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 26 : 8,
                    height: 7,
                    decoration: BoxDecoration(
                      color: active ? ChronivaColors.primaryBlue : Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 26),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const RegisterScreen()),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ChronivaColors.primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text(
                        'Créer un compte gratuitement',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.22)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text(
                        'Se connecter',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Offre Free gratuite à vie · Synchronisé Web, Android & iOS',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF64748B), fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 2. Écran dédié CONNEXION : rapide, épuré, vrai logo Google + consentement Face ID.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _obscure = true;
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _completeLogin() {
    ref.read(chronivaProvider.notifier).login(
          skipOnboarding: true,
          email: _emailCtrl.text,
        );
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _handleFaceIdLogin() async {
    final allowed = await showFaceIdConsentDialog(context, ref);
    if (allowed && mounted) {
      _completeLogin();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connexion', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ),
      body: ChronivaBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
            children: [
              const Row(
                children: [
                  ChronivaLogoBadge(size: 46),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bon retour', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                        Text(
                          'Connectez-vous pour retrouver votre espace.',
                          style: TextStyle(fontSize: 13, color: ChronivaColors.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Adresse e-mail',
                  prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _passCtrl,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: 'Mot de passe',
                  prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      size: 20,
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Lien de réinitialisation envoyé par e-mail.')),
                  ),
                  child: const Text('Mot de passe oublié ?', style: TextStyle(fontSize: 12.5)),
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _completeLogin,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Se connecter', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Row(
                  children: [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text('Accès rapide', style: TextStyle(fontSize: 12, color: ChronivaColors.muted)),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _completeLogin,
                      icon: const GoogleGLogo(size: 19),
                      label: const Text('Google'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _handleFaceIdLogin,
                      icon: const Icon(Icons.face_retouching_natural_rounded, size: 20),
                      label: const Text('Face ID'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text('Nouveau sur Chroniva ?', style: TextStyle(fontSize: 13, color: ChronivaColors.muted)),
                  TextButton(
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const RegisterScreen()),
                    ),
                    child: const Text('Créer un compte', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 3. Écran dédié INSCRIPTION : parcours distinct en 2 étapes, zéro emoji, icônes vectorielles.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  int _step = 0;
  String _selectedRole = 'Entrepreneur';
  bool _obscure = true;
  bool _acceptedTerms = true;
  final _firstNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  static const _roles = [
    (Icons.rocket_launch_rounded, 'Entrepreneur'),
    (Icons.school_rounded, 'Étudiant'),
    (Icons.laptop_mac_rounded, 'Freelance'),
    (Icons.business_center_rounded, 'Salarié'),
  ];

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  int get _passwordStrength {
    final p = _passCtrl.text;
    var score = 0;
    if (p.length >= 8) score++;
    if (p.contains(RegExp(r'[A-Z]'))) score++;
    if (p.contains(RegExp(r'[0-9]'))) score++;
    if (p.length >= 12) score++;
    return score;
  }

  void _finishRegister() {
    ref.read(chronivaProvider.notifier).login(
          skipOnboarding: false,
          name: _firstNameCtrl.text.trim().isNotEmpty ? _firstNameCtrl.text.trim() : null,
          email: _emailCtrl.text.trim().isNotEmpty ? _emailCtrl.text.trim() : null,
          role: _selectedRole,
        );
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final strength = _passwordStrength;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Création de compte (${_step + 1}/2)',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (_step == 1) {
              setState(() => _step = 0);
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: ChronivaBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 28),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 5,
                      decoration: BoxDecoration(
                        color: ChronivaColors.primaryBlue,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 5,
                      decoration: BoxDecoration(
                        color: _step == 1 ? ChronivaColors.accentViolet : ChronivaColors.borderLight,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: ChronivaColors.primaryBlue.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: ChronivaColors.primaryBlue.withValues(alpha: 0.22)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.verified_outlined, color: ChronivaColors.primaryBlue, size: 19),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Offre Free gratuite à vie · Aucune carte bancaire requise',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              if (_step == 0) ...[
                const Text(
                  'Faisons connaissance',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Sélectionnez votre profil pour préparer un espace adapté à votre rythme.',
                  style: TextStyle(fontSize: 13, color: ChronivaColors.muted),
                ),
                const SizedBox(height: 18),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 2.55,
                  children: _roles.map((r) {
                    final active = _selectedRole == r.$2;
                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => setState(() => _selectedRole = r.$2),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: active
                              ? ChronivaColors.primaryBlue.withValues(alpha: 0.12)
                              : Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: active ? ChronivaColors.primaryBlue : ChronivaColors.borderLight,
                            width: active ? 1.8 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              r.$1,
                              size: 19,
                              color: active ? ChronivaColors.primaryBlue : ChronivaColors.muted,
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                r.$2,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: active ? ChronivaColors.primaryBlue : null,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _firstNameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Votre prénom',
                    hintText: 'Ex : Alexandre',
                    prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Adresse e-mail',
                    hintText: 'alexandre@exemple.com',
                    prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => setState(() => _step = 1),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Continuer vers la sécurité', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _finishRegister,
                  icon: const GoogleGLogo(size: 19),
                  label: const Text('Inscription rapide avec Google'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ] else ...[
                const Text(
                  'Sécurisez votre compte',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  'Profil : $_selectedRole · Choisissez un mot de passe robuste.',
                  style: const TextStyle(fontSize: 13, color: ChronivaColors.muted),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _passCtrl,
                  obscureText: _obscure,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: 'Mot de passe',
                    hintText: 'Minimum 8 caractères',
                    prefixIcon: const Icon(Icons.shield_outlined, size: 20),
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: List.generate(4, (i) {
                    final filled = i < strength;
                    final color = strength <= 1
                        ? ChronivaColors.danger
                        : strength == 2
                            ? ChronivaColors.warning
                            : ChronivaColors.success;
                    return Expanded(
                      child: Container(
                        height: 5,
                        margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
                        decoration: BoxDecoration(
                          color: filled ? color : ChronivaColors.borderLight,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 8),
                Text(
                  strength >= 3
                      ? 'Mot de passe robuste'
                      : 'Utilisez au moins 8 caractères, une majuscule et un chiffre.',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: strength >= 3 ? ChronivaColors.success : ChronivaColors.muted,
                  ),
                ),
                const SizedBox(height: 14),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _acceptedTerms,
                  activeColor: ChronivaColors.primaryBlue,
                  onChanged: (v) => setState(() => _acceptedTerms = v ?? true),
                  title: const Text(
                    'J’accepte les Conditions d’utilisation et la Politique de confidentialité (RGPD).',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _acceptedTerms ? _finishRegister : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ChronivaColors.accentViolet,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Créer mon espace Chroniva', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                ),
              ],

              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text('Déjà inscrit ?', style: TextStyle(fontSize: 13, color: ChronivaColors.muted)),
                  TextButton(
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    ),
                    child: const Text('Se connecter', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 4. Onboarding professionnel en 3 étapes (Rythme -> Priorités -> Notifications & Face ID).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  String _workStart = '08:30';
  String _workEnd = '18:00';
  int _focusDuration = 25;
  final Set<String> _selectedGoals = {
    'Structurer mes journées',
    'Avancer sur mes projets',
  };
  bool _morningSummary = true;
  bool _conflictAlerts = true;

  static const _goalOptions = [
    (Icons.calendar_today_rounded, 'Structurer mes journées'),
    (Icons.folder_special_rounded, 'Avancer sur mes projets'),
    (Icons.local_fire_department_rounded, 'Renforcer mes habitudes'),
    (Icons.hourglass_top_rounded, 'Protéger mon temps Focus'),
  ];

  void _finish() {
    ref.read(chronivaProvider.notifier).completeOnboarding(
          workStart: _workStart,
          workEnd: _workEnd,
          focusMinutes: _focusDuration,
        );
  }

  @override
  Widget build(BuildContext context) {
    final faceIdEnabled = ref.watch(chronivaProvider.select((s) => s.faceIdEnabled));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Configuration (${_step + 1}/3)',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        leading: _step > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => setState(() => _step--),
              )
            : null,
        actions: [
          TextButton(onPressed: _finish, child: const Text('Ignorer')),
        ],
      ),
      body: ChronivaBackdrop(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: (_step + 1) / 3,
                    minHeight: 6,
                    backgroundColor: ChronivaColors.borderLight,
                    color: ChronivaColors.primaryBlue,
                  ),
                ),
                const SizedBox(height: 22),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: _step == 0
                        ? _buildStepRhythm()
                        : _step == 1
                            ? _buildStepGoals()
                            : _buildStepSecurity(faceIdEnabled),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (_step < 2) {
                      setState(() => _step++);
                    } else {
                      _finish();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    _step < 2 ? 'Étape suivante' : 'Accéder à mon Dashboard',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepRhythm() {
    return ListView(
      key: const ValueKey('step0'),
      children: [
        const Text('Votre rythme quotidien', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text(
          'Chroniva calibre votre planning et vos créneaux Focus sur vos disponibilités.',
          style: TextStyle(fontSize: 13, color: ChronivaColors.muted),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _workStart,
                decoration: const InputDecoration(labelText: 'Début de journée'),
                items: const ['07:00', '08:00', '08:30', '09:00', '10:00']
                    .map((h) => DropdownMenuItem(value: h, child: Text(h)))
                    .toList(),
                onChanged: (v) => setState(() => _workStart = v ?? '08:30'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _workEnd,
                decoration: const InputDecoration(labelText: 'Fin de journée'),
                items: const ['17:00', '17:30', '18:00', '19:00', '20:00']
                    .map((h) => DropdownMenuItem(value: h, child: Text(h)))
                    .toList(),
                onChanged: (v) => setState(() => _workEnd = v ?? '18:00'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const Text('Durée par défaut d’une session Focus', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Row(
          children: [25, 45, 60].map((mins) {
            final active = _focusDuration == mins;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: mins != 60 ? 10 : 0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => setState(() => _focusDuration = mins),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: active
                          ? ChronivaColors.accentViolet.withValues(alpha: 0.14)
                          : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: active ? ChronivaColors.accentViolet : ChronivaColors.borderLight,
                        width: active ? 1.8 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '$mins min',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: active ? ChronivaColors.accentViolet : null,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          mins == 25 ? 'Pomodoro' : mins == 45 ? 'Standard' : 'Deep Work',
                          style: const TextStyle(fontSize: 11, color: ChronivaColors.muted),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildStepGoals() {
    return ListView(
      key: const ValueKey('step1'),
      children: [
        const Text('Quels sont vos objectifs ?', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text(
          'Sélectionnez vos priorités pour personnaliser votre tableau de bord.',
          style: TextStyle(fontSize: 13, color: ChronivaColors.muted),
        ),
        const SizedBox(height: 18),
        ..._goalOptions.map((item) {
          final selected = _selectedGoals.contains(item.$2);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => setState(() {
                if (selected) {
                  _selectedGoals.remove(item.$2);
                } else {
                  _selectedGoals.add(item.$2);
                }
              }),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: selected
                      ? ChronivaColors.primaryBlue.withValues(alpha: 0.1)
                      : Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selected ? ChronivaColors.primaryBlue : ChronivaColors.borderLight,
                    width: selected ? 1.8 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: (selected ? ChronivaColors.primaryBlue : ChronivaColors.muted)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        item.$1,
                        size: 19,
                        color: selected ? ChronivaColors.primaryBlue : ChronivaColors.muted,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(item.$2, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    ),
                    Icon(
                      selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                      color: selected ? ChronivaColors.primaryBlue : ChronivaColors.muted,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStepSecurity(bool faceIdEnabled) {
    return ListView(
      key: const ValueKey('step2'),
      children: [
        const Text('Rappels & Sécurité', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text(
          'Choisissez les notifications utiles et activez Face ID si vous le souhaitez.',
          style: TextStyle(fontSize: 13, color: ChronivaColors.muted),
        ),
        const SizedBox(height: 18),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                value: _morningSummary,
                onChanged: (v) => setState(() => _morningSummary = v),
                title: const Text('Résumé matinal quotidien', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                subtitle: Text('Chaque matin à $_workStart (UTC+0)', style: const TextStyle(fontSize: 12)),
                activeThumbColor: ChronivaColors.primaryBlue,
              ),
              const Divider(height: 1),
              SwitchListTile(
                value: _conflictAlerts,
                onChanged: (v) => setState(() => _conflictAlerts = v),
                title: const Text('Alertes de conflits horaires', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                subtitle: const Text('Prévenir dès qu’un chevauchement est détecté', style: TextStyle(fontSize: 12)),
                activeThumbColor: ChronivaColors.primaryBlue,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.face_retouching_natural_rounded, color: ChronivaColors.primaryBlue),
                title: const Text('Connexion par Face ID', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                subtitle: Text(
                  faceIdEnabled ? 'Autorisé pour cet appareil' : 'Non activé — demander l’autorisation',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: TextButton(
                  onPressed: () => showFaceIdConsentDialog(context, ref),
                  child: Text(faceIdEnabled ? 'Modifier' : 'Configurer'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
