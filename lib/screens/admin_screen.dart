import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../providers/app_providers.dart';
import 'profile_screen.dart';

class AdminPanelRoute extends ConsumerWidget {
  const AdminPanelRoute({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);

    return profileAsync.when(
      data: (profile) {
        if (profile == null) {
          return const ProfileScreen();
        }
        if (!profile.isAdmin) {
          return Scaffold(
            appBar: AppBar(title: const Text('Admin Panel')),
            body: const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Access denied. Your account does not have admin role in Supabase profiles.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        return const AdminScreen();
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        body: Center(child: Text('Error: $e')),
      ),
    );
  }
}

class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> {
  final _titleEnCtrl = TextEditingController();
  final _titleHiCtrl = TextEditingController();
  final _bodyEnCtrl = TextEditingController();
  final _bodyHiCtrl = TextEditingController();
  String _targetTable = 'festivals';
  bool _saving = false;

  @override
  void dispose() {
    _titleEnCtrl.dispose();
    _titleHiCtrl.dispose();
    _bodyEnCtrl.dispose();
    _bodyHiCtrl.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    if (_titleEnCtrl.text.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      final repo = ref.read(repositoryProvider);
      if (_targetTable == 'festivals') {
        await repo.adminInsertContent('festivals', {
          'name_en': _titleEnCtrl.text.trim(),
          'name_hi': _titleHiCtrl.text.trim(),
          'festival_date': DateTime.now()
              .add(const Duration(days: 7))
              .toIso8601String()
              .split('T')
              .first,
          'tithi': 'Shukla Paksha',
          'significance_en': _bodyEnCtrl.text.trim(),
          'significance_hi': _bodyHiCtrl.text.trim(),
        });
        ref.invalidate(festivalsProvider);
      } else {
        await repo.adminInsertContent('devotional_items', {
          'category': 'mantra',
          'title_en': _titleEnCtrl.text.trim(),
          'title_hi': _titleHiCtrl.text.trim(),
          'deity': 'Sanatan Dharma',
          'lyrics_sa': _bodyHiCtrl.text.trim(),
          'lyrics_hi': _bodyHiCtrl.text.trim(),
          'meaning_en': _bodyEnCtrl.text.trim(),
        });
        ref.invalidate(devotionalItemsProvider);
      }

      if (mounted) {
        _titleEnCtrl.clear();
        _titleHiCtrl.clear();
        _bodyEnCtrl.clear();
        _bodyHiCtrl.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Published to Supabase successfully.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Admin write failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Content Manager')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _targetTable,
            decoration: const InputDecoration(labelText: 'Content Type'),
            items: const [
              DropdownMenuItem(value: 'festivals', child: Text('Hindu Festival')),
              DropdownMenuItem(
                value: 'devotional_items',
                child: Text('Devotional Mantra'),
              ),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _targetTable = v);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _titleEnCtrl,
            decoration: const InputDecoration(labelText: 'Title (English)'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _titleHiCtrl,
            decoration: const InputDecoration(labelText: 'Title (Hindi)'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _bodyEnCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Meaning / Significance (English)',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _bodyHiCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Sanskrit / Hindi Text',
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.saffron),
            onPressed: _saving ? null : _publish,
            child: _saving
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('Publish to Supabase'),
          ),
        ],
      ),
    );
  }
}
