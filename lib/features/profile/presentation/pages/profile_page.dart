import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lutheran/core/services/announcement_service.dart';
import 'package:lutheran/core/services/auth_service.dart';
import 'package:lutheran/core/services/db_service.dart';
import 'package:lutheran/core/services/notification_service.dart';
import 'package:lutheran/core/services/streak_service.dart';
import 'package:lutheran/core/theme/app_colors.dart';
import 'package:lutheran/features/announcements/presentation/pages/announcements_page.dart';
import 'package:lutheran/features/auth/presentation/pages/login_page.dart';
import 'package:lutheran/features/bible/presentation/pages/bible_page.dart';
import 'package:lutheran/features/settings/presentation/pages/settings_page.dart';
import 'package:lutheran/features/settings/presentation/providers/settings_provider.dart';
import 'package:share_plus/share_plus.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  List<Map<String, dynamic>> _verses = [];
  bool _isAdmin = false;
  int _streak = 0;

  @override
  void initState() {
    super.initState();
    _load();
    _streak = StreakService.currentStreak;
    AnnouncementService.isCurrentUserAdmin()
        .then((v) => mounted ? setState(() => _isAdmin = v) : null);
  }

  Future<void> _load() async {
    if (!DbService.isEnabled) {
      if (mounted) setState(() => _verses = []);
      return;
    }
    final verses = await DbService.instance.getAllSavedVerses();
    if (mounted) setState(() => _verses = verses);
  }

  @override
  Widget build(BuildContext context) {
    final dark  = Theme.of(context).brightness == Brightness.dark;
    final user  = FirebaseAuth.instance.currentUser;
    final bg    = dark ? AppColors.surface    : AppColors.surfaceLight;
    final card  = dark ? AppColors.card       : AppColors.cardLight;
    final div   = dark ? AppColors.divider    : AppColors.dividerLight;
    final sp    = Get.find<SettingsProvider>();
    final isEn  = sp.language.value == 'en';

    final name    = user?.displayName ?? (isEn ? 'Guest' : 'Nta konti');
    final email   = user?.email ?? '';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    // Member-since date
    final created   = user?.metadata.creationTime;
    final memberStr = created != null
        ? '${isEn ? "Member since" : "Wavuye"} ${created.year}'
        : null;

    return Scaffold(
      backgroundColor: bg,
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.accent,
        child: CustomScrollView(
          slivers: [
            // ── AppBar ──────────────────────────────────────────────────────
            SliverAppBar(
              pinned: true,
              backgroundColor: bg,
              elevation: 0,
              surfaceTintColor: Colors.transparent,
              title: Text('UMWIRONDORO', style: GoogleFonts.inter(
                fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2,
                color: dark ? AppColors.textTertiary : AppColors.textTertiaryLight)),
              actions: [
                if (user != null)
                  IconButton(
                    icon: Icon(Icons.edit_rounded, size: 20,
                      color: dark ? AppColors.textSecondary : AppColors.textSecondaryLight),
                    onPressed: () => _showEditSheet(context, user, dark),
                  ),
                if (_isAdmin)
                  IconButton(
                    icon: Icon(Icons.admin_panel_settings_rounded, size: 20,
                      color: AppColors.accent),
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const AnnouncementsPage())),
                  ),
              ],
            ),

            SliverToBoxAdapter(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Profile card ───────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppColors.lg, AppColors.sm, AppColors.lg, AppColors.lg),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                    // Gold gradient avatar
                    Container(
                      width: 72, height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.goldGradient,
                      ),
                      child: ClipOval(
                        child: user?.photoURL != null
                            ? Image.network(user!.photoURL!, fit: BoxFit.cover,
                                errorBuilder: (context2, e, s) => _AvatarInitial(initial))
                            : _AvatarInitial(initial),
                      ),
                    ),
                    const SizedBox(width: AppColors.lg),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: GoogleFonts.cormorantGaramond(
                          fontSize: 22, fontWeight: FontWeight.w600,
                          color: dark ? AppColors.textPrimary : AppColors.textPrimaryLight)),
                        if (email.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(email, style: GoogleFonts.inter(
                            fontSize: 12,
                            color: dark ? AppColors.textSecondary : AppColors.textSecondaryLight),
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        ],
                        if (memberStr != null) ...[
                          const SizedBox(height: 4),
                          Text(memberStr, style: GoogleFonts.inter(
                            fontSize: 11,
                            color: dark ? AppColors.textTertiary : AppColors.textTertiaryLight)),
                        ],
                      ],
                    )),
                  ]),
                ),

                // ── Stat cards ─────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppColors.lg),
                  child: Row(children: [
                    _StatCard(
                      value: '$_streak',
                      label: isEn ? 'Day Streak' : 'Iminsi',
                      icon: Icons.local_fire_department_rounded,
                      iconColor: const Color(0xFFFF6B35),
                      dark: dark, card: card, div: div),
                    const SizedBox(width: AppColors.sm),
                    _StatCard(
                      value: '${_verses.length}',
                      label: isEn ? 'Saved' : 'Byabitswe',
                      icon: Icons.bookmark_rounded,
                      iconColor: AppColors.accent,
                      dark: dark, card: card, div: div),
                    const SizedBox(width: AppColors.sm),
                    _StatCard(
                      value: '0',
                      label: isEn ? 'Hymns' : 'Indirimbo',
                      icon: Icons.music_note_rounded,
                      iconColor: const Color(0xFF7B68EE),
                      dark: dark, card: card, div: div),
                  ]),
                ),

                const SizedBox(height: AppColors.xl),

                // ── Saved verses section ───────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppColors.lg, 0, AppColors.lg, AppColors.sm),
                  child: Text(
                    isEn ? 'SAVED VERSES' : 'INZANDIKO ZABITSWE',
                    style: GoogleFonts.inter(
                      fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.0,
                      color: dark ? AppColors.textTertiary : AppColors.textTertiaryLight)),
                ),

                if (_verses.isEmpty)
                  _EmptyVersesState(isEn: isEn, dark: dark, onOpenBible: () {
                    Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const BiblePage()));
                  })
                else
                  ...List.generate(_verses.length, (i) {
                    final v = _verses[i];
                    return _SavedVerseTile(
                      data: v, dark: dark, card: card, div: div,
                      onDelete: () async {
                        await DbService.instance.unsaveVerse(
                          bookId: v['book_id'] as String,
                          chapter: v['chapter'] as int,
                          verse: v['verse'] as int,
                        );
                        _load();
                      },
                    );
                  }),

                const SizedBox(height: AppColors.xl),

                // ── Settings list ──────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppColors.lg, 0, AppColors.lg, AppColors.sm),
                  child: Text(
                    isEn ? 'SETTINGS' : 'IGENAMITERERE',
                    style: GoogleFonts.inter(
                      fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.0,
                      color: dark ? AppColors.textTertiary : AppColors.textTertiaryLight)),
                ),

                Container(
                  margin: const EdgeInsets.symmetric(horizontal: AppColors.lg),
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(AppColors.radiusLg),
                    border: Border.all(color: div)),
                  child: Column(children: [
                    // Language
                    Obx(() => _SettingsTile(
                      icon: Icons.language_rounded,
                      label: isEn ? 'Language' : 'Ururimi',
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: dark ? AppColors.surfaceElevated : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(AppColors.radiusPill)),
                        child: Text(
                          sp.language.value == 'en' ? 'English' : 'Kinyarwanda',
                          style: GoogleFonts.inter(
                            fontSize: 12, fontWeight: FontWeight.w600,
                            color: dark ? AppColors.textPrimary : AppColors.textPrimaryLight)),
                      ),
                      dark: dark,
                      onTap: () => sp.setLanguage(isEn ? 'rw' : 'en'),
                    )),
                    Divider(height: 0, color: div, indent: 56),
                    // Daily reminders
                    Obx(() {
                      final sp2 = Get.find<SettingsProvider>();
                      return _SettingsTile(
                        icon: Icons.notifications_rounded,
                        label: isEn ? 'Daily Reminders' : 'Ibimenyesho bya buri munsi',
                        trailing: Switch.adaptive(
                          value: sp2.notificationsEnabled.value,
                          activeTrackColor: AppColors.accent,
                          onChanged: (v) {
                            HapticFeedback.lightImpact();
                            sp2.toggleNotifications(v);
                          },
                        ),
                        dark: dark,
                        onTap: null,
                      );
                    }),
                    Divider(height: 0, color: div, indent: 56),
                    // Full settings page
                    _SettingsTile(
                      icon: Icons.tune_rounded,
                      label: isEn ? 'More Settings' : 'Indi miterere',
                      trailing: Icon(Icons.chevron_right_rounded, size: 18,
                          color: dark ? AppColors.textTertiary : AppColors.textTertiaryLight),
                      dark: dark,
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const SettingsPage())),
                    ),
                    Divider(height: 0, color: div, indent: 56),
                    // Share
                    _SettingsTile(
                      icon: Icons.share_rounded,
                      label: isEn ? 'Share SpiritHub' : 'Sangira SpiritHub',
                      trailing: Icon(Icons.chevron_right_rounded, size: 18,
                          color: dark ? AppColors.textTertiary : AppColors.textTertiaryLight),
                      dark: dark,
                      onTap: () => Share.share(isEn
                          ? 'Download SpiritHub — Bible, hymns & liturgy for Rwandan Lutherans!'
                          : 'Pakurura SpiritHub — Bibiliya, indirimbo n\'amasengesho y\'Abaluteri b\'u Rwanda!'),
                    ),
                  ]),
                ),

                const SizedBox(height: AppColors.lg),

                // ── Sign out / Sign in ─────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppColors.lg),
                  child: user != null
                      ? _SignOutButton(isEn: isEn, dark: dark,
                          onTap: () => _confirmSignOut(context, isEn))
                      : _SignInButton(isEn: isEn, dark: dark,
                          onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const LoginPage()))),
                ),

                const SizedBox(height: AppColors.xxl),
              ],
            )),
          ],
        ),
      ),
    );
  }

  void _confirmSignOut(BuildContext context, bool isEn) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEn ? 'Sign Out' : 'Sohoka',
          style: GoogleFonts.cormorantGaramond(fontSize: 20, fontWeight: FontWeight.w600)),
        content: Text(
          isEn ? 'Are you sure you want to sign out?' : 'Urifuza gusohoka?',
          style: GoogleFonts.inter(fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isEn ? 'Cancel' : 'Oya',
              style: GoogleFonts.inter(color: Colors.grey))),
          ElevatedButton(
            onPressed: () async { Navigator.pop(ctx); await AuthService.signOut(); },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade400, foregroundColor: Colors.white),
            child: Text(isEn ? 'Sign Out' : 'Yego, Sohoka',
              style: GoogleFonts.inter(fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }

  void _showEditSheet(BuildContext context, User user, bool dark) {
    final nameCtrl = TextEditingController(text: user.displayName ?? '');
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: dark ? AppColors.card : AppColors.cardLight,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppColors.radiusXl))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(width: 28, height: 3, margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: dark ? Colors.white24 : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(AppColors.radiusPill))),
            Text('Hindura Amazina', style: GoogleFonts.cormorantGaramond(
              fontSize: 20, fontWeight: FontWeight.w600,
              color: dark ? AppColors.textPrimary : AppColors.textPrimaryLight)),
            const SizedBox(height: 14),
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: 'Amazina',
                prefixIcon: const Icon(Icons.person_rounded),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
            const SizedBox(height: 14),
            SizedBox(width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (nameCtrl.text.trim().isNotEmpty) {
                    await user.updateDisplayName(nameCtrl.text.trim());
                    if (context.mounted) { Navigator.pop(context); setState(() {}); }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: Text('Bika', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
              )),
          ]),
      ),
    );
  }
}

// ─── Avatar initial ───────────────────────────────────────────────────────────
class _AvatarInitial extends StatelessWidget {
  final String initial;
  const _AvatarInitial(this.initial);
  @override
  Widget build(BuildContext context) => Center(
    child: Text(initial, style: GoogleFonts.cormorantGaramond(
      fontSize: 28, fontWeight: FontWeight.w600, color: Colors.black87)));
}

// ─── Stat card ────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color iconColor;
  final bool dark;
  final Color card;
  final Color div;
  const _StatCard({
    required this.value, required this.label, required this.icon,
    required this.iconColor, required this.dark,
    required this.card, required this.div});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(AppColors.radiusMd),
        border: Border.all(color: div)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(height: 6),
        Text(value, style: GoogleFonts.cormorantGaramond(
          fontSize: 22, fontWeight: FontWeight.w600,
          color: dark ? AppColors.textPrimary : AppColors.textPrimaryLight)),
        Text(label, style: GoogleFonts.inter(
          fontSize: 10, fontWeight: FontWeight.w500,
          color: dark ? AppColors.textTertiary : AppColors.textTertiaryLight),
          textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
      ]),
    ),
  );
}

// ─── Empty verses state ───────────────────────────────────────────────────────
class _EmptyVersesState extends StatelessWidget {
  final bool isEn;
  final bool dark;
  final VoidCallback onOpenBible;
  const _EmptyVersesState({required this.isEn, required this.dark, required this.onOpenBible});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppColors.xxl, vertical: AppColors.xl),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.bookmark_border_rounded, size: 40,
        color: dark ? AppColors.textTertiary : AppColors.textTertiaryLight),
      const SizedBox(height: 12),
      Text(
        isEn ? 'Tap any verse to save it here'
             : 'Kanda inzandiko iyo ari yo yose uyibike hano',
        textAlign: TextAlign.center,
        style: GoogleFonts.inter(fontSize: 14, height: 1.6,
          color: dark ? AppColors.textSecondary : AppColors.textSecondaryLight)),
      const SizedBox(height: 16),
      GestureDetector(
        onTap: onOpenBible,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppColors.xl, vertical: AppColors.md),
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppColors.radiusPill),
            border: Border.all(color: AppColors.accent.withValues(alpha: 0.3))),
          child: Text(
            isEn ? 'Open Bible' : 'Fungura Bibiliya',
            style: GoogleFonts.inter(
              fontSize: 13, fontWeight: FontWeight.w600,
              color: AppColors.accent)),
        ),
      ),
    ]),
  );
}

// ─── Settings tile ────────────────────────────────────────────────────────────
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget trailing;
  final bool dark;
  final VoidCallback? onTap;
  const _SettingsTile({
    required this.icon, required this.label, required this.trailing,
    required this.dark, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(AppColors.radiusLg),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppColors.lg, vertical: 14),
      child: Row(children: [
        Icon(icon, size: 20,
          color: dark ? AppColors.textSecondary : AppColors.textSecondaryLight),
        const SizedBox(width: AppColors.md),
        Expanded(child: Text(label, style: GoogleFonts.inter(
          fontSize: 14, fontWeight: FontWeight.w500,
          color: dark ? AppColors.textPrimary : AppColors.textPrimaryLight))),
        trailing,
      ]),
    ),
  );
}

// ─── Sign out / Sign in buttons ───────────────────────────────────────────────
class _SignOutButton extends StatelessWidget {
  final bool isEn;
  final bool dark;
  final VoidCallback onTap;
  const _SignOutButton({required this.isEn, required this.dark, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.red.shade400.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppColors.radiusLg),
        border: Border.all(color: Colors.red.shade400.withValues(alpha: 0.3))),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.logout_rounded, size: 18, color: Colors.red.shade400),
        const SizedBox(width: 8),
        Text(isEn ? 'Sign Out' : 'Sohoka',
          style: GoogleFonts.inter(
            fontSize: 14, fontWeight: FontWeight.w600,
            color: Colors.red.shade400)),
      ]),
    ),
  );
}

class _SignInButton extends StatelessWidget {
  final bool isEn;
  final bool dark;
  final VoidCallback onTap;
  const _SignInButton({required this.isEn, required this.dark, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius: BorderRadius.circular(AppColors.radiusLg)),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.login_rounded, size: 18, color: Colors.black87),
        const SizedBox(width: 8),
        Text(isEn ? 'Sign In' : 'Injira',
          style: GoogleFonts.inter(
            fontSize: 14, fontWeight: FontWeight.w700, color: Colors.black87)),
      ]),
    ),
  );
}

// ─── Saved Verse Tile ─────────────────────────────────────────────────────────
class _SavedVerseTile extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool dark;
  final Color card;
  final Color div;
  final VoidCallback onDelete;
  const _SavedVerseTile({
    required this.data, required this.dark,
    required this.card, required this.div, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final ref  = '${data['book_name']} ${data['chapter']}:${data['verse']}';
    final text = data['text'] as String? ?? '';

    return Dismissible(
      key: Key('verse_${data['book_id']}_${data['chapter']}_${data['verse']}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red.shade400,
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white)),
      onDismissed: (_) => onDelete(),
      child: Container(
        margin: const EdgeInsets.fromLTRB(
          AppColors.lg, 4, AppColors.lg, 4),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(AppColors.radiusMd),
          border: Border.all(color: div)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.bookmark_rounded, size: 13, color: AppColors.accent),
            const SizedBox(width: 6),
            Text(ref, style: GoogleFonts.inter(
              fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.5,
              color: dark ? AppColors.textSecondary : AppColors.textSecondaryLight)),
            const Spacer(),
            GestureDetector(
              onTap: () => NotificationService.showInstant(title: ref, body: text),
              child: Icon(Icons.notifications_none_rounded, size: 16,
                color: dark ? AppColors.textTertiary : AppColors.textTertiaryLight)),
          ]),
          const SizedBox(height: 8),
          Text(text, style: GoogleFonts.notoSerif(
            fontSize: 14, height: 1.75,
            color: dark ? AppColors.textPrimary : AppColors.textPrimaryLight)),
        ]),
      ),
    );
  }
}
