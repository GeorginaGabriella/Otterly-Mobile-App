import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_colors.dart';
import '../../models/friend_profile_model.dart';
import '../../providers/social_profile_provider.dart';
import '../events/event_screen.dart';
import '../organization/organization_screen.dart';
import '../profile/profile_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String selectedCategory = 'All';

  final List<String> categories = [
    'All',
    'Students',
    'Posts',
    'Events',
    'Organizations',
  ];

  @override
  void initState() {
    super.initState();
    // The directory query and faculty filter are shared with the Friends
    // screen. Start Search from a clean slate so a filter picked there does
    // not silently narrow the results here.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(socialProfileProvider.notifier).clearFilters();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(socialProfileProvider.notifier).clearFilters();
  }

  void _openStudentProfile(String studentId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileScreen(studentId: studentId, showAppBar: true),
      ),
    );
  }

  void _openPostAuthor(ProfilePostItem post) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => post.isOwnPost
            ? const ProfileScreen(showAppBar: true)
            : ProfileScreen(studentId: post.authorId, showAppBar: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<String>(socialProfileProvider.select((s) => s.searchQuery), (
      previous,
      next,
    ) {
      if (next.isEmpty && _searchController.text.isNotEmpty) {
        _searchController.clear();
      }
    });

    final socialState = ref.watch(socialProfileProvider);
    final query = socialState.searchQuery.trim();
    final students = socialState.filteredDirectory;
    final posts = socialState.searchPosts(query);

    final showStudents =
        selectedCategory == 'All' || selectedCategory == 'Students';
    final showPosts =
        selectedCategory == 'Posts' ||
        (selectedCategory == 'All' && query.isNotEmpty);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Discover',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppColors.burgundy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Find your friends and campus community!',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Search bar
                  TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      ref
                          .read(socialProfileProvider.notifier)
                          .updateSearchQuery(value);
                    },
                    decoration: InputDecoration(
                      hintText: selectedCategory == 'Posts'
                          ? 'Search posts, topics, places...'
                          : 'Search name, username, NIM...',
                      hintStyle: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.pink,
                      ),
                      suffixIcon: socialState.searchQuery.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear search',
                              onPressed: _clearSearch,
                              icon: const Icon(Icons.close_rounded),
                            )
                          : null,
                      filled: true,
                      fillColor: AppColors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: AppColors.pink,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Search categories
            SizedBox(
              height: 48,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final isSelected = selectedCategory == category;

                  return ChoiceChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (_) {
                      if (category == 'Events') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const EventsScreen(),
                          ),
                        );
                      } else if (category == 'Organizations') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const OrganizationScreen(),
                          ),
                        );
                      } else {
                        setState(() {
                          selectedCategory = category;
                        });
                      }
                    },
                    selectedColor: AppColors.pink,
                    backgroundColor: AppColors.white,
                    side: const BorderSide(color: AppColors.border),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? AppColors.white
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    showCheckmark: false,
                  );
                },
              ),
            ),

            const SizedBox(height: 4),

            // Search results
            Expanded(
              child: socialState.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.pink),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                      children: [
                        if (showStudents) ...[
                          _SectionTitle(
                            query.isEmpty
                                ? 'Suggested Students'
                                : 'Students (${students.length})',
                          ),
                          if (students.isEmpty)
                            const _EmptyResult(
                              icon: Icons.person_search_rounded,
                              message: 'No students found',
                            )
                          else
                            ...students.map(
                              (student) => _StudentResultCard(
                                student: student,
                                onTap: () => _openStudentProfile(student.id),
                              ),
                            ),
                        ],
                        if (showPosts) ...[
                          if (showStudents) const SizedBox(height: 8),
                          _SectionTitle(
                            query.isEmpty
                                ? 'Latest Posts'
                                : 'Posts (${posts.length})',
                          ),
                          if (posts.isEmpty)
                            const _EmptyResult(
                              icon: Icons.article_outlined,
                              message: 'No posts found',
                            )
                          else
                            ...posts.map(
                              (post) => _PostResultCard(
                                post: post,
                                onTap: () => _openPostAuthor(post),
                              ),
                            ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: AppColors.textDark,
        ),
      ),
    );
  }
}

class _EmptyResult extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyResult({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        children: [
          Icon(icon, size: 42, color: AppColors.textSecondary),
          const SizedBox(height: 8),
          Text(message, style: const TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _StudentResultCard extends StatelessWidget {
  final StudentProfileModel student;
  final VoidCallback onTap;

  const _StudentResultCard({required this.student, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: AppColors.cream,
          backgroundImage: student.avatar.isNotEmpty
              ? AssetImage(student.avatar)
              : null,
          child: student.avatar.isEmpty
              ? const Icon(Icons.person, color: AppColors.burgundy)
              : null,
        ),
        title: Text(
          student.fullName,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            '@${student.username}\n'
            '${student.faculty}',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ),
        isThreeLine: true,
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 15,
          color: AppColors.pink,
        ),
      ),
    );
  }
}

class _PostResultCard extends StatelessWidget {
  final ProfilePostItem post;
  final VoidCallback onTap;

  const _PostResultCard({required this.post, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.cream,
                    backgroundImage: post.authorAvatar.isNotEmpty
                        ? AssetImage(post.authorAvatar)
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.authorName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13.5,
                            color: AppColors.textDark,
                          ),
                        ),
                        Text(
                          post.timeAgo,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cream,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      post.category,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.burgundy,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                post.content,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.35,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    post.isLiked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 15,
                    color: AppColors.pink,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${post.likesCount}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 15,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${post.commentsCount}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (post.location != null && post.location!.isNotEmpty) ...[
                    const SizedBox(width: 14),
                    const Icon(
                      Icons.location_on_outlined,
                      size: 15,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text(
                        post.location!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
