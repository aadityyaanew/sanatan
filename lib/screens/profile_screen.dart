import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  bool _busy = false;
  bool _notifEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadNotifState();
  }

  Future<void> _loadNotifState() async {
    final enabled =
        await ref.read(offlineCacheProvider).getNotificationsEnabled();
    if (mounted) setState(() => _notifEnabled = enabled);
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

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final profileAsync = ref.watch(userProfileProvider);
    final bookmarksAsync = ref.watch(bookmarksProvider);
    final selectedRashi = ref.watch(selectedRashiProvider);
    final lang = ref.watch(languageProvider);
    final themeMode = ref.watch(themeModeProvider);
    final user = ref.read(repositoryProvider).currentUser;

    final rashiInfo = DefaultSpiritualData.allRashis.firstWhere(
      (r) => r.key == selectedRashi,
      orElse: () => DefaultSpiritualData.allRashis.first,
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            // Vibrant Saffron-Crimson Profile Hero Banner (matches Home & Admin)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFE65100), Color(0xFF9B0000)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                    ),
                  ),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.goldLight,
                        width: 1.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'ॐ',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user == null
                              ? strings.devotee
                              : (profileAsync.value?.displayName ?? strings.devotee),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${rashiInfo.symbol} ${strings.pick(rashiInfo.nameEn, rashiInfo.nameHi)} • ${user == null ? strings.pick("Guest Mode", "अतिथि मोड") : (user.email ?? "")}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          // Auth / Account Card
          SpiritualCard(
            backgroundColor: AppColors.cardBg(context),
            child: user == null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isSignUp
                            ? 'Create Sanatan Account'
                            : 'Sign In with Supabase',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Sync your Rashi, bookmarks, and preferences securely across devices.',
                        style: TextStyle(
                          color: AppColors.textMuted(context),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_isSignUp) ...[
                        TextField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Display Name',
                          ),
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
                        decoration:
                            const InputDecoration(labelText: 'Password'),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.saffron,
                              ),
                              onPressed: _busy ? null : _submitAuth,
                              child: _busy
                                  ? const SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(_isSignUp ? 'Sign Up' : 'Sign In'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.g_mobiledata_rounded, size: 24),
                          label: const Text('Continue with Google'),
                          onPressed: _busy
                              ? null
                              : () async {
                                  setState(() => _busy = true);
                                  try {
                                    await ref
                                        .read(repositoryProvider)
                                        .signInWithGoogle();
                                  } catch (e) {
                                    if (mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text('Google Auth error: $e'),
                                        ),
                                      );
                                    }
                                  } finally {
                                    if (mounted) setState(() => _busy = false);
                                  }
                                },
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            setState(() => _isSignUp = !_isSignUp),
                        child: Text(
                          _isSignUp
                              ? 'Already have an account? Sign In'
                              : 'New here? Create an account',
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AppColors.saffronSoftBg(context),
                            child: Icon(
                              Icons.person,
                              color: AppColors.saffronColor(context),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profileAsync.value?.displayName ?? 'Devotee',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  user.email ?? '',
                                  style: TextStyle(
                                    color: AppColors.textMuted(context),
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              await ref.read(repositoryProvider).signOut();
                              ref.invalidate(userProfileProvider);
                            },
                            child: const Text('Sign Out'),
                          ),
                        ],
                      ),
                      if (profileAsync.value?.isAdmin == true) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.admin_panel_settings_outlined),
                            label: Text(strings.adminPanel),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const AdminScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
          ),

          const SizedBox(height: 18),
          SectionHeader(title: strings.pick('Preferences', 'प्राथमिकताएँ')),
          const SizedBox(height: 8),
          SpiritualCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.auto_awesome,
                    color: AppColors.saffronColor(context),
                  ),
                  title: Text(strings.selectRashi),
                  subtitle: Text('${rashiInfo.nameEn} (${rashiInfo.westernName})'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showRashiPickerSheet(context, ref),
                ),
                Divider(height: 1, color: AppColors.dividerColor(context)),
                ListTile(
                  leading: Icon(
                    Icons.translate_rounded,
                    color: AppColors.saffronColor(context),
                  ),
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
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            themeMode == ThemeMode.dark
                                ? Icons.dark_mode_rounded
                                : Icons.light_mode_rounded,
                            color: AppColors.saffronColor(context),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              strings.pick('Appearance', 'थीम (रंग-रूप)'),
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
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
                  secondary: Icon(
                    Icons.notifications_active_outlined,
                    color: AppColors.saffronColor(context),
                  ),
                  activeThumbColor: AppColors.saffronColor(context),
                  title: Text(strings.pick(
                    'Daily 6:00 AM Panchang & Rashi Reminder',
                    'दैनिक सुबह 6 बजे पंचांग रिमाइंडर',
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

          const SizedBox(height: 18),
          SectionHeader(title: strings.bookmarks),
          const SizedBox(height: 8),
          bookmarksAsync.when(
            data: (items) {
              if (items.isEmpty) {
                return SpiritualCard(
                  child: Text(
                    strings.pick(
                      'No bookmarks yet. Tap the bookmark icon on any Gita shloka, mantra, puja, or festival.',
                      'अभी कोई बुकमार्क नहीं है।',
                    ),
                    style: TextStyle(color: AppColors.textMuted(context)),
                  ),
                );
              }
              return SpiritualCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: items.map((b) {
                    return ListTile(
                      leading: Icon(
                        Icons.bookmark_rounded,
                        color: AppColors.saffronColor(context),
                      ),
                      title: Text(b.titleSnapshot),
                      subtitle: Text(b.itemType.toUpperCase()),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline_rounded),
                        onPressed: () {
                          ref.read(bookmarksProvider.notifier).toggle(
                                itemType: b.itemType,
                                itemId: b.itemId,
                                title: b.titleSnapshot,
                              );
                        },
                      ),
                    );
                  }).toList(),
                ),
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('Error: $e'),
          ),
        ],
        ),
      ),
    );
  }
}
