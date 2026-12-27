import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

  Widget _iconBox(BuildContext context, IconData icon) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.isDark(context)
            ? const Color(0xFF1E1E1E)
            : AppColors.saffronSoftBg(context),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 19, color: AppColors.saffronColor(context)),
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

    final rashiInfo = DefaultSpiritualData.allRashis.firstWhere(
      (r) => r.key == selectedRashi,
      orElse: () => DefaultSpiritualData.allRashis.first,
    );
    final displayName = user == null
        ? strings.devotee
        : (profileAsync.value?.displayName ?? strings.devotee);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
          children: [
            // Flat Minimal Kuku FM Top Bar
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.textPrimary(context),
                  ),
                ),
                Text(
                  strings.profileAndSettings,
                  style: TextStyle(
                    color: AppColors.textPrimary(context),
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Flat Profile Identity directly on #0A0A0A
            Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: AppColors.saffronSoftBg(context),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.saffronColor(context),
                      width: 1.6,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'ॐ',
                    style: TextStyle(
                      color: AppColors.saffronColor(context),
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: TextStyle(
                          color: AppColors.textPrimary(context),
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user == null
                            ? strings.pick('Guest Mode • Sign in to sync', 'अतिथि मोड • सिंक के लिए साइन इन करें')
                            : (user.email ?? ''),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textMuted(context),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // 3-Column Compact Dark Stats Strip (Kuku FM style)
            Row(
              children: [
                Expanded(
                  child: _StatTile(
                    value: '$_malasCompleted',
                    label: strings.pick('Malas', 'मालाएँ'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatTile(
                    value: '$bookmarkCount',
                    label: strings.pick('Saved', 'सहेजे गए'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatTile(
                    value: rashiInfo.symbol,
                    label: strings.pick(rashiInfo.nameEn, rashiInfo.nameHi),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Account Action Buttons
            if (user == null && !_showAuthForm) ...[
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.saffronColor(context),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => setState(() => _showAuthForm = true),
                child: Text(
                  strings.pick('Sign In / Create Account', 'साइन इन / खाता बनाएँ'),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.isDark(context)
                      ? const Color(0xFF1A1A1A)
                      : AppColors.creamCard,
                  foregroundColor: AppColors.textPrimary(context),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: AppColors.dividerColor(context)),
                  ),
                ),
                icon: const Icon(Icons.g_mobiledata_rounded, size: 24),
                label: const Text(
                  'Continue with Google',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                onPressed: _busy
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
              SpiritualCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _isSignUp ? 'Create Account' : 'Sign In',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 20),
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
                        backgroundColor: AppColors.saffronColor(context),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _busy ? null : _submitAuth,
                      child: _busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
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
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              if (profileAsync.value?.isAdmin == true) ...[
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.saffronColor(context),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.admin_panel_settings_outlined),
                  label: Text(
                    strings.adminPanel,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AdminScreen()),
                    );
                  },
                ),
                const SizedBox(height: 10),
              ],
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.isDark(context)
                      ? const Color(0xFF1A1A1A)
                      : AppColors.creamCard,
                  foregroundColor: AppColors.textPrimary(context),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: AppColors.dividerColor(context)),
                  ),
                ),
                icon: const Icon(Icons.logout_rounded, size: 19),
                label: const Text(
                  'Sign Out',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                onPressed: () async {
                  await ref.read(repositoryProvider).signOut();
                  ref.invalidate(userProfileProvider);
                },
              ),
            ],

            const SizedBox(height: 22),
            SectionHeader(title: strings.pick('Preferences', 'प्राथमिकताएँ')),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: AppColors.cardBg(context),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.dividerColor(context)),
              ),
              child: Material(
                type: MaterialType.transparency,
                borderRadius: BorderRadius.circular(18),
                clipBehavior: Clip.antiAlias,
                child: Column(
                children: [
                  ListTile(
                    leading: _iconBox(context, Icons.nights_stay_rounded),
                    title: Text(strings.selectRashi),
                    subtitle: Text('${rashiInfo.nameEn} (${rashiInfo.westernName})'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => showRashiPickerSheet(context, ref),
                  ),
                  Divider(height: 1, color: AppColors.dividerColor(context)),
                  ListTile(
                    leading: _iconBox(context, Icons.translate_rounded),
                    title: Text(strings.pick('Language', 'भाषा')),
                    subtitle: Text(lang == 'hi' ? 'हिन्दी (Hindi)' : 'English'),
                    trailing: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'en', label: Text('EN')),
                        ButtonSegment(value: 'hi', label: Text('हिं')),
                      ],
                      selected: {lang},
                      onSelectionChanged: (s) {
                        ref
                            .read(languageProvider.notifier)
                            .setLanguage(s.first);
                      },
                    ),
                  ),
                  Divider(height: 1, color: AppColors.dividerColor(context)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _iconBox(
                              context,
                              themeMode == ThemeMode.dark
                                  ? Icons.dark_mode_rounded
                                  : Icons.light_mode_rounded,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                strings.pick('Appearance', 'थीम (रंग-रूप)'),
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<ThemeMode>(
                            segments: [
                              ButtonSegment(
                                value: ThemeMode.light,
                                icon: const Icon(Icons.light_mode_outlined, size: 16),
                                label: Text(strings.pick('Light', 'लाइट')),
                              ),
                              ButtonSegment(
                                value: ThemeMode.dark,
                                icon: const Icon(Icons.dark_mode_outlined, size: 16),
                                label: Text(strings.pick('Dark', 'डार्क')),
                              ),
                              ButtonSegment(
                                value: ThemeMode.system,
                                icon: const Icon(Icons.brightness_auto_outlined, size: 16),
                                label: Text(strings.pick('Auto', 'ऑटो')),
                              ),
                            ],
                            selected: {themeMode},
                            onSelectionChanged: (s) {
                              ref
                                  .read(themeModeProvider.notifier)
                                  .setThemeMode(s.first);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: AppColors.dividerColor(context)),
                  SwitchListTile(
                    secondary: _iconBox(context, Icons.notifications_active_outlined),
                    activeThumbColor: AppColors.saffronColor(context),
                    title: Text(strings.pick(
                      'Daily 6:00 AM Reminder',
                      'दैनिक सुबह 6 बजे रिमाइंडर',
                    )),
                    value: _notifEnabled,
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
                ],
                ),
              ),
            ),

            if (user != null) ...[
              const SizedBox(height: 18),
              Center(
                child: TextButton.icon(
                  onPressed: _confirmDeleteAccount,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: Colors.red.shade400,
                  ),
                  label: Text(
                    strings.pick('Delete Account', 'खाता हटाएँ'),
                    style: TextStyle(color: Colors.red.shade400),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String value;
  final String label;

  const _StatTile({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBg(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.dividerColor(context)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: AppColors.textPrimary(context),
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textMuted(context),
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
