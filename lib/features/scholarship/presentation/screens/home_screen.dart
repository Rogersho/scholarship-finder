import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/scholarship_provider.dart';
import 'package:scholarship_jona/features/announcement/providers/announcement_provider.dart';
import '../../../auth/providers/auth_provider.dart';
import 'scholarship_list_screen.dart';
import '../../../../features/announcement/presentation/screens/announcement_list_screen.dart';

import '../../../../core/theme/theme_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isAdminAsync = ref.watch(isAdminProvider);
    final themeMode = ref.watch(themeModeProvider);

    final screens = [
      const ScholarshipListScreen(),
      const AnnouncementListScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('ScholarConnect'),
        actions: [
          IconButton(
            icon: Icon(
              themeMode == ThemeMode.light ? Icons.dark_mode : Icons.light_mode,
            ),
            tooltip: 'Toggle Theme',
            onPressed: () {
              ref
                  .read(themeModeProvider.notifier)
                  .state = themeMode == ThemeMode.light
                  ? ThemeMode.dark
                  : ThemeMode.light;
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () {
              ref.invalidate(activeScholarshipsProvider);
              ref.invalidate(recentAnnouncementsProvider);
              ref.invalidate(
                announcementsProvider,
              ); // Invalidate all announcements too
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Refreshing content...'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
          isAdminAsync.when(
            data: (isAdmin) => IconButton(
              icon: Icon(
                isAdmin ? Icons.dashboard : Icons.admin_panel_settings,
              ),
              onPressed: () => context.push(isAdmin ? '/admin' : '/login'),
              tooltip: isAdmin ? 'Admin Dashboard' : 'Admin Login',
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
      body: screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school),
            label: 'Scholarships',
          ),
          NavigationDestination(
            icon: Icon(Icons.campaign_outlined),
            selectedIcon: Icon(Icons.campaign),
            label: 'Announcements',
          ),
        ],
      ),
    );
  }
}
