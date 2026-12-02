import 'package:flutter/material.dart';

class StoryListWidget extends StatelessWidget {
  final ValueChanged<String> onStoryTap;

  const StoryListWidget({
    super.key,
    required this.onStoryTap,
  });

  final List<Map<String, dynamic>> stories = const [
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

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 105,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: stories.length,
        itemBuilder: (context, index) {
          final story = stories[index];
          final name = story['name'] as String;
          final image = story['image'] as String;

          return Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: () => onStoryTap(name),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFE23C64),
                        width: 2,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 27,
                      backgroundColor: const Color(0xFFFFD464),
                      backgroundImage: AssetImage(image),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF38252A),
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
