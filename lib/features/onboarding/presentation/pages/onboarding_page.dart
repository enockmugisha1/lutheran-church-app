import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lutheran/core/services/auth_service.dart';
import 'package:lutheran/core/theme/app_colors.dart';
import 'package:lutheran/core/widgets/auth_gate.dart';
import 'package:lutheran/features/auth/presentation/pages/login_page.dart';
import 'package:lutheran/features/settings/presentation/providers/settings_provider.dart';
import 'package:lutheran/core/services/notification_service.dart';

// ── Onboarding — shown once on first launch via AuthGate ─────────────────────
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with TickerProviderStateMixin {
  final _pageCtrl = PageController();
  int _current = 0;
  bool _loading = false;

  static const _totalPages = 4;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  Future<void> _markDoneAndGo() async {
    final settings = Get.find<SettingsProvider>();
    await settings.markOnboardingDone();
    await NotificationService.syncSchedule(enabled: true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (ctx, a, b) => const AuthGate(),
      transitionsBuilder: (ctx, anim, b, child) =>
          FadeTransition(opacity: anim, child: child),
      transitionDuration: const Duration(milliseconds: 400),
    ));
  }

  Future<void> _continueAsGuest() async {
    setState(() => _loading = true);
    await AuthService.signInAnonymously();
    await _markDoneAndGo();
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _loading = true);
    await AuthService.signInWithGoogle();
    await _markDoneAndGo();
  }

  void _goToEmail() async {
    final settings = Get.find<SettingsProvider>();
    await settings.markOnboardingDone();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (ctx, a, b) => const LoginPage(),
      transitionsBuilder: (ctx, anim, b, child) =>
          FadeTransition(opacity: anim, child: child),
      transitionDuration: const Duration(milliseconds: 400),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(children: [
        // Background glow
        Positioned(
          top: -120, right: -80,
          child: Container(
            width: 300, height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                AppColors.maroon.withValues(alpha: 0.35),
                Colors.transparent,
              ]),
            ),
          ),
        ),
        Positioned(
          bottom: -60, left: -60,
          child: Container(
            width: 240, height: 240,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                AppColors.accent.withValues(alpha: 0.08),
                Colors.transparent,
              ]),
            ),
          ),
        ),

        Column(children: [
          // Skip button
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: _current < _totalPages - 1
                  ? TextButton(
                      onPressed: () => _pageCtrl.animateToPage(
                        _totalPages - 1,
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut),
                      child: Text('Simbuka',
                        style: GoogleFonts.inter(
                          fontSize: 13, fontWeight: FontWeight.w500,
                          color: AppColors.textTertiary)),
                    )
                  : const SizedBox(height: 44),
            ),
          ),

          // Pages
          Expanded(
            child: PageView(
              controller: _pageCtrl,
              onPageChanged: (i) => setState(() => _current = i),
              children: [
                _SlideWelcome(),
                _SlideHymnal(),
                _SlideAiGuide(),
                _SlideSignIn(
                  loading: _loading,
                  onGoogle: _signInWithGoogle,
                  onEmail: _goToEmail,
                  onGuest: _continueAsGuest,
                ),
              ],
            ),
          ),

          // Bottom: dots + next button
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 0, 28, 48),
            child: Column(children: [
              // Dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_totalPages, (i) {
                  final active = i == _current;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: active ? 20 : 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: active
                          ? AppColors.accent
                          : AppColors.accent.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(999)),
                  );
                }),
              ),
              const SizedBox(height: 24),

              // Next button (hidden on sign-in slide)
              if (_current < _totalPages - 1)
                SizedBox(
                  width: double.infinity, height: 52,
                  child: ElevatedButton(
                    onPressed: () => _pageCtrl.nextPage(
                      duration: const Duration(milliseconds: 380),
                      curve: Curves.easeInOut),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.black,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppColors.radiusLg)),
                    ),
                    child: Text('Komeza', style: GoogleFonts.inter(
                      fontSize: 15, fontWeight: FontWeight.w700)),
                  ),
                )
              else
                const SizedBox(height: 52),
            ]),
          ),
        ]),
      ]),
    );
  }
}

// ── Slide 1: Welcome / Mountain hero ─────────────────────────────────────────
class _SlideWelcome extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 32),
            // Hero icon
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.church_rounded,
                  color: Colors.black87, size: 34),
            ),
            const SizedBox(height: 32),
            Text('Murakaza neza\nmuri SpiritHub',
              style: GoogleFonts.cormorantGaramond(
                fontSize: 36, fontWeight: FontWeight.w600,
                color: AppColors.textPrimary, height: 1.15)),
            const SizedBox(height: 12),
            Container(width: 40, height: 2,
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                borderRadius: BorderRadius.circular(1))),
            const SizedBox(height: 16),
            Text(
              'Ibikoresho by\'Ijambo ry\'Imana, indirimbo n\'amasengesho\nby\'Abaluteri b\'u Rwanda.',
              style: GoogleFonts.inter(
                fontSize: 14, height: 1.75,
                color: AppColors.textSecondary)),
            const Spacer(),
            // Feature pills
            Wrap(spacing: 8, runSpacing: 8, children: const [
              _FeaturePill('📖 Bibiliya'),
              _FeaturePill('🎵 Indirimbo'),
              _FeaturePill('🗓 Kalendari'),
              _FeaturePill('✝ Liturgiya'),
              _FeaturePill('🤖 AI Guide'),
            ]),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ── Slide 2: IGITABO showcase ─────────────────────────────────────────────────
class _SlideHymnal extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 32),
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.3))),
              child: const Icon(Icons.music_note_rounded,
                  color: AppColors.accent, size: 34),
            ),
            const SizedBox(height: 32),
            Text('414 indirimbo\nz\'Ikinyarwanda',
              style: GoogleFonts.cormorantGaramond(
                fontSize: 36, fontWeight: FontWeight.w600,
                color: AppColors.textPrimary, height: 1.15)),
            const SizedBox(height: 12),
            Container(width: 40, height: 2,
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                borderRadius: BorderRadius.circular(1))),
            const SizedBox(height: 16),
            Text(
              'Indirimbo zose z\'IGITABO — TURIRIMBIRE IMANA ziri hano. Shakisha, soma no kuririmba.',
              style: GoogleFonts.inter(
                fontSize: 14, height: 1.75,
                color: AppColors.textSecondary)),
            const SizedBox(height: 32),
            // Hymn preview cards
            ...['Bakristo mutunganye · #1',
                'Imana y\'Indatirwa · #42',
                'Yesu Kristo Azutse · #107'].map((h) =>
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppColors.lg, vertical: AppColors.md),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(AppColors.radiusMd),
                  border: Border.all(color: AppColors.divider)),
                child: Row(children: [
                  const Icon(Icons.music_note_rounded,
                    size: 14, color: AppColors.accent),
                  const SizedBox(width: 10),
                  Text(h, style: GoogleFonts.inter(
                    fontSize: 13, fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary)),
                ]),
              )),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

// ── Slide 3: AI Guide preview ─────────────────────────────────────────────────
class _SlideAiGuide extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 32),
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                color: AppColors.maroon.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.maroon.withValues(alpha: 0.3))),
              child: const Icon(Icons.auto_awesome_rounded,
                  color: Color(0xFFE8A0A0), size: 34),
            ),
            const SizedBox(height: 32),
            Text('Ubufasha bw\'ikiyobora\nkuri Bibiliya',
              style: GoogleFonts.cormorantGaramond(
                fontSize: 34, fontWeight: FontWeight.w600,
                color: AppColors.textPrimary, height: 1.15)),
            const SizedBox(height: 12),
            Container(width: 40, height: 2,
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                borderRadius: BorderRadius.circular(1))),
            const SizedBox(height: 16),
            Text(
              'Baza ikibazo ku Bibiliya, usabe indirimbo, cyangwa wifashe mu masengesho — AI irasubiza mu Kinyarwanda.',
              style: GoogleFonts.inter(
                fontSize: 14, height: 1.75,
                color: AppColors.textSecondary)),
            const SizedBox(height: 28),
            // Mock chat bubbles
            _ChatBubble(
              text: 'Sobanura Yohana 3:16 mu magambo yoroshye',
              isUser: true),
            const SizedBox(height: 10),
            _ChatBubble(
              text: 'Imana yakunze isi cyane ku buryo yarahaye Umwana wayo w\'ikinege...',
              isUser: false),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

// ── Slide 4: Sign In ──────────────────────────────────────────────────────────
class _SlideSignIn extends StatelessWidget {
  final bool loading;
  final VoidCallback onGoogle;
  final VoidCallback onEmail;
  final VoidCallback onGuest;
  const _SlideSignIn({
    required this.loading, required this.onGoogle,
    required this.onEmail, required this.onGuest});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 32),
            Text('Injira',
              style: GoogleFonts.cormorantGaramond(
                fontSize: 40, fontWeight: FontWeight.w600,
                color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Text('Bika ibyabitswe, inzandiko n\'akamaro kawe',
              style: GoogleFonts.inter(
                fontSize: 14, height: 1.6,
                color: AppColors.textSecondary)),
            const SizedBox(height: 40),

            if (loading)
              const Center(child: CircularProgressIndicator(
                color: AppColors.accent))
            else ...[
              // Google
              _AuthButton(
                label: 'Injira na Google',
                icon: Icons.g_mobiledata_rounded,
                onTap: onGoogle,
                style: _AuthStyle.gold),
              const SizedBox(height: 12),
              // Email
              _AuthButton(
                label: 'Injira na Email',
                icon: Icons.email_outlined,
                onTap: onEmail,
                style: _AuthStyle.outline),
              const SizedBox(height: 20),
              // Guest
              Center(
                child: GestureDetector(
                  onTap: onGuest,
                  child: Text('Komeza nta konti',
                    style: GoogleFonts.inter(
                      fontSize: 13, fontWeight: FontWeight.w500,
                      color: AppColors.textTertiary,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.textTertiary)),
                ),
              ),
            ],
            const Spacer(),
            Text(
              'Hamwe n\'itorero ry\'Abaluteri b\'u Rwanda',
              style: GoogleFonts.inter(
                fontSize: 11, color: AppColors.textTertiary),
              textAlign: TextAlign.center),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────
class _FeaturePill extends StatelessWidget {
  final String label;
  const _FeaturePill(this.label);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppColors.md, vertical: AppColors.sm),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppColors.radiusPill),
      border: Border.all(color: AppColors.divider)),
    child: Text(label, style: GoogleFonts.inter(
      fontSize: 12, fontWeight: FontWeight.w500,
      color: AppColors.textSecondary)),
  );
}

class _ChatBubble extends StatelessWidget {
  final String text;
  final bool isUser;
  const _ChatBubble({required this.text, required this.isUser});

  @override
  Widget build(BuildContext context) => Align(
    alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.72),
      padding: const EdgeInsets.symmetric(
        horizontal: AppColors.md, vertical: AppColors.sm + 2),
      decoration: BoxDecoration(
        color: isUser
            ? AppColors.accent.withValues(alpha: 0.15)
            : AppColors.card,
        borderRadius: BorderRadius.circular(AppColors.radiusMd),
        border: Border.all(
          color: isUser
              ? AppColors.accent.withValues(alpha: 0.3)
              : AppColors.divider)),
      child: Text(text, style: GoogleFonts.inter(
        fontSize: 13, height: 1.5,
        color: AppColors.textPrimary)),
    ),
  );
}

enum _AuthStyle { gold, outline }

class _AuthButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final _AuthStyle style;
  const _AuthButton({
    required this.label, required this.icon,
    required this.onTap, required this.style});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        gradient: style == _AuthStyle.gold ? AppColors.goldGradient : null,
        color: style == _AuthStyle.outline ? Colors.transparent : null,
        borderRadius: BorderRadius.circular(AppColors.radiusLg),
        border: style == _AuthStyle.outline
            ? Border.all(color: AppColors.divider)
            : null,
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 20,
          color: style == _AuthStyle.gold ? Colors.black87 : AppColors.textPrimary),
        const SizedBox(width: 10),
        Text(label, style: GoogleFonts.inter(
          fontSize: 14, fontWeight: FontWeight.w600,
          color: style == _AuthStyle.gold ? Colors.black87 : AppColors.textPrimary)),
      ]),
    ),
  );
}
