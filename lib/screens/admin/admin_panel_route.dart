import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_providers.dart';
import '../profile_screen.dart';
import 'admin_content_tab.dart';
import 'admin_users_tab.dart';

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

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  int _userCount = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.saffron,
          unselectedLabelColor: AppColors.mutedText,
          indicatorColor: AppColors.saffron,
          tabs: [
            Tab(text: 'Users ($_userCount)'),
            const Tab(text: 'Content'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          AdminUsersTab(
            onCountChanged: (count) {
              if (mounted && _userCount != count) {
                setState(() => _userCount = count);
              }
            },
          ),
          const AdminContentTab(),
        ],
      ),
    );
  }
}
