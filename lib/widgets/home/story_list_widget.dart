import 'package:flutter/material.dart';

class StoryListWidget extends StatelessWidget {
  final ValueChanged<String> onStoryTap;

  const StoryListWidget({
    super.key,
    required this.onStoryTap,
  });

  static const List<Map<String, String>> stories = [
    {
      'name': 'Your Story',
      'image': 'assets/images/stories/your_story.png',
    },
    {
      'name': 'Garini',
      'image': 'assets/images/stories/garini.png',
    },
    {
      'name': 'Celine',
      'image': 'assets/images/stories/celine.png',
    },
    {
      'name': 'Felicia',
      'image': 'assets/images/stories/felicia.png',
    },
    {
      'name': 'Frans',
      'image': 'assets/images/stories/frans.png',
    },
  ];

  Widget _buildStoryImage(String imagePath) {
    return Container(
      width: 62,
      height: 62,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFFE23C64),
          width: 2,
        ),
      ),
      child: ClipOval(
        child: Image.asset(
          imagePath,
          width: 54,
          height: 54,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: const Color(0xFFFFD464),
              alignment: Alignment.center,
              child: const Icon(
                Icons.person_rounded,
                size: 30,
                color: Color(0xFFB0183D),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 105,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: stories.length,
        separatorBuilder: (context, index) =>
            const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final story = stories[index];
          final name = story['name']!;
          final image = story['image']!;

          return GestureDetector(
            onTap: () => onStoryTap(name),
            child: SizedBox(
              width: 62,
              child: Column(
                children: [
                  _buildStoryImage(image),
                  const SizedBox(height: 6),
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF38252A),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
