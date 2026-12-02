import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

enum ActivityType {
  like,
  comment,
  friendRequest,
  event,
  organization,
  follow,
}

class ActivityItem {
  final String id;
  final String name;
  final String message;
  final String time;
  final ActivityType type;
  final bool isRead;
  final bool hasAction;

  const ActivityItem({
    required this.id,
    required this.name,
    required this.message,
    required this.time,
    required this.type,
    this.isRead = false,
    this.hasAction = false,
  });

  ActivityItem copyWith({
    bool? isRead,
    bool? hasAction,
  }) {
    return ActivityItem(
      id: id,
      name: name,
      message: message,
      time: time,
      type: type,
      isRead: isRead ?? this.isRead,
      hasAction: hasAction ?? this.hasAction,
    );
  }
}

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  String selectedFilter = 'All';

  late List<ActivityItem> activities;

  @override
  void initState() {
    super.initState();

    activities = [
      const ActivityItem(
        id: '1',
        name: 'Georgina Gabriella',
        message: 'liked your post.',
        time: '5 minutes ago',
        type: ActivityType.like,
      ),
      const ActivityItem(
        id: '2',
        name: 'Garini Cinkalisty',
        message: 'commented on your post.',
        time: '20 minutes ago',
        type: ActivityType.comment,
      ),
      const ActivityItem(
        id: '3',
        name: 'Celine Aurora Anastasia',
        message: 'sent you a friend request.',
        time: '1 hour ago',
        type: ActivityType.friendRequest,
        hasAction: true,
      ),
      const ActivityItem(
        id: '4',
        name: 'UNTAR Campus',
        message: 'posted a new campus event.',
        time: '3 hours ago',
        type: ActivityType.event,
      ),
      const ActivityItem(
        id: '5',
        name: 'Fransiska',
        message: 'started following you.',
        time: 'Yesterday',
        type: ActivityType.follow,
      ),
      const ActivityItem(
        id: '6',
        name: 'Technology Club',
        message: 'shared a new organization update.',
        time: 'Yesterday',
        type: ActivityType.organization,
      ),
    ];
  }

  List<ActivityItem> get filteredActivities {
    if (selectedFilter == 'Unread') {
      return activities.where((item) => !item.isRead).toList();
    }

    return activities;
  }

  int get unreadCount {
    return activities.where((item) => !item.isRead).length;
  }

  IconData _getIcon(ActivityType type) {
    switch (type) {
      case ActivityType.like:
        return Icons.favorite_rounded;
      case ActivityType.comment:
        return Icons.chat_bubble_rounded;
      case ActivityType.friendRequest:
        return Icons.person_add_alt_1_rounded;
      case ActivityType.event:
        return Icons.event_rounded;
      case ActivityType.organization:
        return Icons.groups_rounded;
      case ActivityType.follow:
        return Icons.person_add_rounded;
    }
  }

  Color _getIconColor(ActivityType type) {
    switch (type) {
      case ActivityType.like:
        return AppColors.pink;
      case ActivityType.comment:
        return Colors.blue;
      case ActivityType.friendRequest:
        return Colors.orange;
      case ActivityType.event:
        return Colors.deepPurple;
      case ActivityType.organization:
        return Colors.teal;
      case ActivityType.follow:
        return AppColors.burgundy;
    }
  }

  void _markAsRead(String id) {
    setState(() {
      activities = activities.map((item) {
        if (item.id == id) {
          return item.copyWith(isRead: true);
        }
        return item;
      }).toList();
    });
  }

  void _markAllAsRead() {
    setState(() {
      activities = activities.map((item) {
        return item.copyWith(isRead: true);
      }).toList();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All notifications marked as read.'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _handleFriendRequest(String id, bool accepted) {
    setState(() {
      activities.removeWhere((item) => item.id == id);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          accepted
              ? 'Friend request accepted!'
              : 'Friend request declined.',
        ),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = filteredActivities;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Activity',
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: AppColors.burgundy,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Stay updated with your campus community.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Mark all as read',
                    onPressed:
                        unreadCount == 0 ? null : _markAllAsRead,
                    icon: const Icon(
                      Icons.done_all_rounded,
                      color: AppColors.pink,
                      size: 25,
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 10,
              ),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: AppColors.pink,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.notifications_active_rounded,
                        color: AppColors.white,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'You have new updates!',
                            style: TextStyle(
                              color: AppColors.burgundy,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$unreadCount unread notifications',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 12,
              ),
              child: Row(
                children: [
                  _buildFilter('All'),
                  const SizedBox(width: 10),
                  _buildFilter('Unread'),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 8,
              ),
              child: Text(
                selectedFilter == 'Unread'
                    ? 'Unread Notifications (${items.length})'
                    : 'Recent Activity (${items.length})',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
            ),

            Expanded(
              child: items.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        4,
                        20,
                        20,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];

                        return _buildActivityCard(item);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilter(String filter) {
    final selected = selectedFilter == filter;

    return ChoiceChip(
      label: Text(filter),
      selected: selected,
      onSelected: (_) {
        setState(() {
          selectedFilter = filter;
        });
      },
      selectedColor: AppColors.pink,
      backgroundColor: AppColors.white,
      side: const BorderSide(color: AppColors.border),
      showCheckmark: false,
      labelStyle: TextStyle(
        color: selected ? AppColors.white : AppColors.textSecondary,
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
    );
  }

  Widget _buildActivityCard(ActivityItem item) {
    return GestureDetector(
      onTap: () => _markAsRead(item.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: item.isRead ? AppColors.white : AppColors.cream,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 23,
              backgroundColor: AppColors.cream,
              child: Icon(
                _getIcon(item.type),
                color: _getIconColor(item.type),
                size: 22,
              ),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 13,
                        height: 1.5,
                      ),
                      children: [
                        TextSpan(
                          text: item.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(text: ' ${item.message}'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.time,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),

                  if (item.hasAction) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _handleFriendRequest(
                              item.id,
                              true,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.pink,
                              foregroundColor: AppColors.white,
                              elevation: 0,
                            ),
                            child: const Text('Accept'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _handleFriendRequest(
                              item.id,
                              false,
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.burgundy,
                              side: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                            child: const Text('Decline'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            if (!item.isRead)
              Container(
                width: 9,
                height: 9,
                margin: const EdgeInsets.only(top: 5, left: 8),
                decoration: const BoxDecoration(
                  color: AppColors.pink,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_off_outlined,
              size: 65,
              color: AppColors.pink.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 16),
            const Text(
              'You are all caught up!',
              style: TextStyle(
                color: AppColors.burgundy,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'There are no notifications to show right now.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
