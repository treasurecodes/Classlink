import 'package:classlink/controllers/story_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StoryAvatar extends StatelessWidget {
  final String userId;
  final String imageUrl;
  final double radius;
  final VoidCallback? onTap;

  const StoryAvatar({
    super.key,
    required this.userId,
    required this.imageUrl,
    this.radius = 24,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final StoryController storyController = Get.find<StoryController>();

    return StreamBuilder(
      stream: storyController.hasActiveStory(userId),
      builder: (context, snapshot) {
        final hasStory = snapshot.data ?? false;

        final avatar = Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: hasStory ? const Color(0xFF0044FF) : Colors.transparent,
            ),
          ),
          child: CircleAvatar(
            radius: radius,
            backgroundImage:
                (imageUrl.isNotEmpty && imageUrl.startsWith('http'))
                ? NetworkImage(imageUrl)
                : const NetworkImage(
                    "https://heroesvillains.com/cdn/shop/files/TSAALYDMPU_2.jpg?v=1774549267",
                  ),
          ),
        );

        if (onTap != null) {
          return GestureDetector(onTap: onTap, child: avatar);
        }

        return avatar;
      },
    );
  }
}
