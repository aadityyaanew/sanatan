import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/app_theme.dart';
import '../data/default_spiritual_data.dart';
import '../providers/app_providers.dart';
import '../services/notification_service.dart';
import '../widgets/spiritual_widgets.dart';
import 'admin/admin_panel_route.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  bool _isSignUp = false;
  bool _showAuthForm = false;
  bool _busy = false;
  bool _notifEnabled = true;
  int _malasCompleted = 0;

  @override
  void initState() {
    super.initState();
    _loadLocalState();
  }

  Future<void> _loadLocalState() async {
    final enabled =
        await ref.read(offlineCacheProvider).getNotificationsEnabled();
    final prefs = await SharedPreferences.getInstance();
    final malas = prefs.getInt('japa_malas_completed') ?? 0;
    if (mounted) {
      setState(() {
        _notifEnabled = enabled;
        _malasCompleted = malas;
      });
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitAuth() async {
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text.trim();
    if (email.isEmpty || password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid email and 6+ character password.'),
        ),
      );
      return;
    }

    setState(() => _busy = true);
    try {
      final repo = ref.read(repositoryProvider);
      if (_isSignUp) {
        await repo.signUp(
          email,
          password,
          _nameCtrl.text.trim().isEmpty ? 'Devotee' : _nameCtrl.text.trim(),
        );
      } else {
        await repo.signIn(email, password);
      }
      ref.invalidate(userProfileProvider);
      ref.invalidate(bookmarksProvider);
      if (mounted) {
        setState(() => _showAuthForm = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isSignUp ? 'Account created & signed in.' : 'Welcome back!',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Auth error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmDeleteAccount() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account?'),
        content: const Text(
          'This will sign you out and request account deletion. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await ref.read(repositoryProvider).signOut();
    ref.invalidate(userProfileProvider);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Signed out. Contact support to finalize data removal.'),
      ),
    );
  }

  Future<void> _showLanguageSheet(String currentLang) async {
    final isDark = AppColors.isDark(context);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? const Color(0xFF141414) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(
                'Change Language',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            ListTile(
              title: const Text('English'),
              trailing: currentLang == 'en'
                  ? const Icon(Icons.check_rounded, color: Color(0xFFFF6D00))
                  : null,
              onTap: () {
                ref.read(languageProvider.notifier).setLanguage('en');
                Navigator.of(ctx).pop();
              },
            ),
            ListTile(
              title: const Text('हिन्दी (Hindi)'),
              trailing: currentLang == 'hi'
                  ? const Icon(Icons.check_rounded, color: Color(0xFFFF6D00))
                  : null,
              onTap: () {
                ref.read(languageProvider.notifier).setLanguage('hi');
                Navigator.of(ctx).pop();
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Future<void> _showThemeSheet(ThemeMode currentMode) async {
    final isDark = AppColors.isDark(context);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? const Color(0xFF141414) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(
                'Appearance',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dark_mode_outlined),
              title: const Text('Dark'),
              trailing: currentMode == ThemeMode.dark
                  ? const Icon(Icons.check_rounded, color: Color(0xFFFF6D00))
                  : null,
              onTap: () {
                ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark);
                Navigator.of(ctx).pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.light_mode_outlined),
              title: const Text('Light'),
              trailing: currentMode == ThemeMode.light
                  ? const Icon(Icons.check_rounded, color: Color(0xFFFF6D00))
                  : null,
              onTap: () {
                ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.light);
                Navigator.of(ctx).pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.brightness_auto_outlined),
              title: const Text('System Default'),
              trailing: currentMode == ThemeMode.system
                  ? const Icon(Icons.check_rounded, color: Color(0xFFFF6D00))
                  : null,
              onTap: () {
                ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.system);
                Navigator.of(ctx).pop();
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final profileAsync = ref.watch(userProfileProvider);
    final bookmarksAsync = ref.watch(bookmarksProvider);
    final selectedRashi = ref.watch(selectedRashiProvider);
    final lang = ref.watch(languageProvider);
    final themeMode = ref.watch(themeModeProvider);
    final user = ref.read(repositoryProvider).currentUser;
    final bookmarkCount = bookmarksAsync.value?.length ?? 0;

    final isDark = AppColors.isDark(context);
    final bgColor = isDark ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
    final fgColor = isDark ? const Color(0xFFFFFFFF) : const Color(0xFF111111);
    final mutedColor = isDark ? const Color(0xFF9E9E9E) : const Color(0xFF6B6B6B);
    const accentOrange = Color(0xFFFF6D00);

    final rashiInfo = DefaultSpiritualData.allRashis.firstWhere(
      (r) => r.key == selectedRashi,
      orElse: () => DefaultSpiritualData.allRashis.first,
    );

    final themeLabel = switch (themeMode) {
      ThemeMode.dark => strings.pick('Dark', 'डार्क'),
      ThemeMode.light => strings.pick('Light', 'लाइट'),
      ThemeMode.system => strings.pick('System Default', 'सिस्टम'),
    };

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 40),
          children: [
            // Minimal Back Arrow Header
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: Icon(Icons.arrow_back_rounded, color: fgColor, size: 26),
              ),
            ),

            // Section: My Profile
            _SectionHeading(
              title: strings.pick('My Profile', 'मेरी प्रोफ़ाइल'),
              color: fgColor,
            ),

            // Language Quick Switch (matches reference top switch row)
            _SettingsRow(
              icon: Icons.flag_outlined,
              label: strings.pick(
                'Use app in Hindi',
                'ऐप का उपयोग अंग्रेज़ी में करें',
              ),
              fgColor: fgColor,
              mutedColor: mutedColor,
              trailing: Switch.adaptive(
                value: lang == 'hi',
                activeThumbColor: Colors.white,
                activeTrackColor: accentOrange,
                inactiveThumbColor: Colors.white,
                inactiveTrackColor:
                    isDark ? const Color(0xFF3A3A3A) : const Color(0xFFD0D0D0),
                onChanged: (isHi) {
                  ref
                      .read(languageProvider.notifier)
                      .setLanguage(isHi ? 'hi' : 'en');
                },
              ),
              onTap: () {
                ref
                    .read(languageProvider.notifier)
                    .setLanguage(lang == 'hi' ? 'en' : 'hi');
              },
            ),

            _SettingsRow(
              icon: Icons.translate_outlined,
              label: strings.pick('Change Language', 'भाषा बदलें'),
              subtitle: lang == 'hi' ? 'हिन्दी' : 'English',
              fgColor: fgColor,
              mutedColor: mutedColor,
              onTap: () => _showLanguageSheet(lang),
            ),

            _SettingsRow(
              icon: Icons.nights_stay_outlined,
              label: strings.pick('Your Rashi', 'आपकी राशि'),
              subtitle:
                  '${strings.pick(rashiInfo.nameEn, rashiInfo.nameHi)} · ${rashiInfo.westernName}',
              fgColor: fgColor,
              mutedColor: mutedColor,
              onTap: () => showRashiPickerSheet(context, ref),
            ),

            _SettingsRow(
              icon: Icons.notifications_outlined,
              label: strings.pick('Notifications', 'सूचनाएँ (6:00 AM)'),
              fgColor: fgColor,
              mutedColor: mutedColor,
              trailing: Switch.adaptive(
                value: _notifEnabled,
                activeThumbColor: Colors.white,
                activeTrackColor: accentOrange,
                inactiveThumbColor: Colors.white,
                inactiveTrackColor:
                    isDark ? const Color(0xFF3A3A3A) : const Color(0xFFD0D0D0),
                onChanged: (v) async {
                  setState(() => _notifEnabled = v);
                  await ref
                      .read(offlineCacheProvider)
                      .setNotificationsEnabled(v);
                  await ref
                      .read(repositoryProvider)
                      .updateProfile(notificationsEnabled: v);
                  if (v) {
                    await NotificationService.instance.requestPermissions();
                    await NotificationService.instance
                        .scheduleDailyPanchangReminder(
                      hour: 6,
                      minute: 0,
                      rashiName: rashiInfo.nameEn,
                    );
                  } else {
                    await NotificationService.instance.cancelAll();
                  }
                },
              ),
              onTap: null,
            ),

            _SettingsRow(
              icon: Icons.bookmark_border_rounded,
              label: strings.pick('My Sadhana & Saved', 'साधना और सहेजे गए'),
              subtitle: '$_malasCompleted Malas • $bookmarkCount Saved',
              fgColor: fgColor,
              mutedColor: mutedColor,
              onTap: null,
              showChevron: false,
            ),

            const SizedBox(height: 18),

            // Section: Account
            _SectionHeading(
              title: strings.pick('Account', 'खाता'),
              color: fgColor,
            ),

            if (user == null && !_showAuthForm) ...[
              _SettingsRow(
                icon: Icons.person_outline_rounded,
                label: strings.pick('Sign In / Create Account', 'साइन इन / खाता बनाएँ'),
                subtitle: strings.pick('Guest mode • Sync bookmarks', 'अतिथि मोड'),
                fgColor: fgColor,
                mutedColor: mutedColor,
                onTap: () => setState(() => _showAuthForm = true),
              ),
              _SettingsRow(
                icon: Icons.g_mobiledata_rounded,
                label: 'Continue with Google',
                fgColor: fgColor,
                mutedColor: mutedColor,
                onTap: _busy
                    ? null
                    : () async {
                        final messenger = ScaffoldMessenger.of(context);
                        setState(() => _busy = true);
                        try {
                          await ref.read(repositoryProvider).signInWithGoogle();
                        } catch (e) {
                          if (mounted) {
                            messenger.showSnackBar(
                              SnackBar(content: Text('Google Auth error: $e')),
                            );
                          }
                        } finally {
                          if (mounted) setState(() => _busy = false);
                        }
                      },
              ),
            ] else if (user == null && _showAuthForm) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _isSignUp ? 'Create Account' : 'Sign In',
                          style: TextStyle(
                            color: fgColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close_rounded, color: mutedColor, size: 20),
                          onPressed: () => setState(() => _showAuthForm = false),
                        ),
                      ],
                    ),
                    if (_isSignUp) ...[
                      TextField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(labelText: 'Display Name'),
                      ),
                      const SizedBox(height: 10),
                    ],
                    TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _passwordCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Password'),
                    ),
                    const SizedBox(height: 14),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: fgColor,
                        foregroundColor: bgColor,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: _busy ? null : _submitAuth,
                      child: _busy
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: bgColor,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(_isSignUp ? 'Create Account' : 'Sign In'),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _isSignUp = !_isSignUp),
                      child: Text(
                        _isSignUp
                            ? 'Already have an account? Sign In'
                            : 'New here? Create an account',
                        style: TextStyle(color: mutedColor),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              _SettingsRow(
                icon: Icons.verified_user_outlined,
                label: profileAsync.value?.displayName ?? strings.devotee,
                subtitle: user?.email ?? '',
                fgColor: fgColor,
                mutedColor: mutedColor,
                onTap: null,
                showChevron: false,
              ),
              if (profileAsync.value?.isAdmin == true)
                _SettingsRow(
                  icon: Icons.admin_panel_settings_outlined,
                  label: strings.adminPanel,
                  fgColor: fgColor,
                  mutedColor: mutedColor,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AdminScreen()),
                    );
                  },
                ),
              _SettingsRow(
                icon: Icons.logout_rounded,
                label: strings.pick('Sign Out', 'साइन आउट'),
                fgColor: fgColor,
                mutedColor: mutedColor,
                onTap: () async {
                  await ref.read(repositoryProvider).signOut();
                  ref.invalidate(userProfileProvider);
                },
              ),
              _SettingsRow(
                icon: Icons.delete_outline_rounded,
                label: strings.pick('Delete Account', 'खाता हटाएँ'),
                fgColor: Colors.redAccent,
                mutedColor: mutedColor,
                onTap: _confirmDeleteAccount,
              ),
            ],

            const SizedBox(height: 18),

            // Section: Customize App
            _SectionHeading(
              title: strings.pick('Customize App', 'ऐप सेटिंग्स'),
              color: fgColor,
            ),

            _SettingsRow(
              icon: Icons.contrast_outlined,
              label: strings.pick('Appearance', 'थीम (डार्क / लाइट)'),
              subtitle: themeLabel,
              fgColor: fgColor,
              mutedColor: mutedColor,
              onTap: () => _showThemeSheet(themeMode),
            ),

            const SizedBox(height: 18),

            // Section: Support
            _SectionHeading(
              title: strings.pick('Support', 'सहायता'),
              color: fgColor,
            ),

            _SettingsRow(
              icon: Icons.chat_bubble_outline_rounded,
              label: strings.pick('Help and Support', 'मदद और सहायता'),
              fgColor: fgColor,
              mutedColor: mutedColor,
              onTap: () {
                launchUrl(
                  Uri.parse('https://sanatanone.in/about'),
                  mode: LaunchMode.externalApplication,
                );
              },
            ),

            _SettingsRow(
              icon: Icons.privacy_tip_outlined,
              label: strings.pick('Privacy Policy', 'गोपनीयता नीति'),
              fgColor: fgColor,
              mutedColor: mutedColor,
              onTap: () {
                launchUrl(
                  Uri.parse('https://sanatanone.in/privacy'),
                  mode: LaunchMode.externalApplication,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;
  final Color color;

  const _SectionHeading({required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
      child: Text(
        title,
        style: TextStyle(
          color: color,
          fontSize: 19,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.2,
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final Color fgColor;
  final Color mutedColor;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;

  const _SettingsRow({
    required this.icon,
    required this.label,
    required this.fgColor,
    required this.mutedColor,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 23, color: fgColor.withValues(alpha: 0.9)),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: fgColor,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: mutedColor,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else if (showChevron)
              Icon(
                Icons.chevron_right_rounded,
                color: mutedColor,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}
