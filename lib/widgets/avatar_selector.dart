import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_constants.dart';

class AvatarSelector extends StatelessWidget {
  final String selectedAvatar;
  final ValueChanged<String> onChanged;

  const AvatarSelector({
    super.key,
    required this.selectedAvatar,
    required this.onChanged,
  });

  static const List<String> avatars = [
    AppConstants.otterMascotAvatarPath,
    AppConstants.pinkAvatarPath,
    AppConstants.blueAvatarPath,
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Choose Your Otter Avatar',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            // Shrink avatars to fit narrow phones instead of overflowing.
            const maxSize = 105.0;
            const gap = 16.0;
            final fitSize =
                (constraints.maxWidth - gap * (avatars.length - 1)) /
                avatars.length;
            final size = fitSize.clamp(56.0, maxSize);

            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < avatars.length; i++) ...[
                  if (i > 0) const SizedBox(width: gap),
                  _buildAvatarOption(avatars[i], size),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        const Center(
          child: Text(
            'Choose your favorite character!',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarOption(String avatar, double size) {
    final isSelected = selectedAvatar == avatar;

    return GestureDetector(
      onTap: () => onChanged(avatar),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(5),
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.white,
          border: Border.all(
            color: isSelected ? AppColors.pink : AppColors.border,
            width: isSelected ? 3 : 1.5,
          ),
        ),
        child: Stack(
          children: [
            ClipOval(
              child: Image.asset(
                avatar,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            if (isSelected)
              const Positioned(
                right: 0,
                bottom: 0,
                child: CircleAvatar(
                  radius: 14,
                  backgroundColor: AppColors.pink,
                  child: Icon(Icons.check, color: AppColors.white, size: 17),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
