import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_colors.dart';
import '../../core/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/social_profile_provider.dart';
import '../../widgets/media/post_composer_sheet.dart';
import '../activity/activity_screen.dart';
import '../friends/friends_screen.dart';
import '../home/home_screen.dart';
import '../lost_found/lost_found_screen.dart';
import '../profile/profile_screen.dart';
import '../search/search_screen.dart';

class MainNavigation extends ConsumerStatefulWidget {
  const MainNavigation({super.key});

  @override
  ConsumerState<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends ConsumerState<MainNavigation> {
  int _selectedIndex = 0;

  final List<String> _titles = [
    'Home',
    'Search',
    'Create',
    'Activity',
    'Lost & Found',
    'Profile',
  ];

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _selectedIndex == 0
          ? null
          : AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              title: Text(
                _titles[_selectedIndex],
                style: const TextStyle(
                  color: AppColors.burgundy,
                  fontWeight: FontWeight.bold,
                ),
              ),
              actions: [
                if (_selectedIndex == 5) ...[
                  _buildFriendsButton(),
                  IconButton(
                    icon: const Icon(
                      Icons.logout_rounded,
                      color: AppColors.burgundy,
                    ),
                    onPressed: _showLogoutDialog,
                  ),
                ],
              ],
            ),
      body: switch (_selectedIndex) {
        0 => const HomeScreen(),
        1 => const SearchScreen(),
        2 => PostComposerSheet(
            authorName: user?.fullName ?? 'Otter Friend',
            authorAvatar: user?.avatar ?? AppConstants.pinkAvatarPath,
            asFullPage: true,
            onPublish: (result) async {
              final messenger = ScaffoldMessenger.of(context);
              final activeUser = user ?? buildFallbackDemoUser();

              await ref.read(socialProfileProvider.notifier).addProfilePost(
                    author: activeUser,
                    category: result.category,
                    content: result.content,
                    location: result.location,
                    audience: result.audience,
                    imagePaths: result.imagePaths,
                    videoPath: result.videoPath,
                  );

              if (!mounted) return;

              setState(() {
                _selectedIndex = 0;
              });

              messenger.showSnackBar(
                const SnackBar(
                  content: Text('Postingan berhasil dipublikasikan!'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
          ),
        3 => const ActivityScreen(),
        4 => const LostFoundScreen(),
        5 => const ProfileScreen(showAppBar: false),
        _ => const HomeScreen(),
      },
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.pink,
        unselectedItemColor: AppColors.textSecondary,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 10,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 10),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_rounded),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline_rounded),
            label: 'Create',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_none_rounded),
            label: 'Activity',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.find_in_page_outlined),
            label: 'Lost & Found',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildFriendsButton() {
    final pendingCount =
        ref.watch(socialProfileProvider).incomingRequests.length;

    return IconButton(
      tooltip: 'Friends & Requests',
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FriendsScreen(
              initialTabIndex: pendingCount > 0 ? 1 : 0,
            ),
          ),
        );
      },
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(
            Icons.people_outline_rounded,
            color: AppColors.burgundy,
          ),
          if (pendingCount > 0)
            Positioned(
              right: -4,
              top: -4,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: AppColors.pink,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(
                  minWidth: 16,
                  minHeight: 16,
                ),
                child: Text(
                  '$pendingCount',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.background,
          title: const Text(
            'Logout',
            style: TextStyle(
              color: AppColors.burgundy,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.pink,
                foregroundColor: AppColors.white,
              ),
              onPressed: () async {
                Navigator.pop(dialogContext);

                await ref.read(authProvider.notifier).logout();

                if (!mounted) return;

                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/',
                  (route) => false,
                );
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }
}
