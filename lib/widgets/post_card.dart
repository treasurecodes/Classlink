import 'package:classlink/screens/full_screen_video.dart';
import 'package:classlink/screens/others_profile.dart';
import 'package:flutter/material.dart';
import 'package:classlink/data/models/post_model.dart';
import 'package:classlink/data/models/user_model.dart';
import 'package:video_player/video_player.dart';

class PostCard extends StatefulWidget {
  final PostModel post;
  final UserModel user;

  const PostCard({super.key, required this.post, required this.user});

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
VideoPlayerController? controller;

@override
void initState() {
  super.initState();

  if (widget.post.videoUrl.isNotEmpty) {
    controller =
        VideoPlayerController.networkUrl(Uri.parse(widget.post.videoUrl))
          ..initialize().then((_) {
            if (mounted) setState(() {});
          });
  }
}

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// ================= HEADER =================
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundImage: NetworkImage(widget.post.profileImage),
              ),
              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () {
                        final currentUserId = widget.user.id;
                        final postUserId = widget.post.userId;
                        if (currentUserId == postUserId) {
                          return;
                        }
                        Navigator.push(context, MaterialPageRoute(builder: (context) => OthersProfile(userId: widget.post.userId)));
                      },
                      child: Text(
                        widget.post.fullName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "@${widget.post.username}",
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  widget.post.visibility.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.blue,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(width: 6),

              Icon(Icons.more_horiz, color: Colors.grey.shade600),
            ],
          ),

          const SizedBox(height: 12),

          /// ================= CONTENT =================
          Text(
            widget.post.content,
            style: const TextStyle(fontSize: 14, height: 1.4),
          ),

          const SizedBox(height: 12),

          /// ================= MEDIA =================
          if (widget.post.imageUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                widget.post.imageUrl,
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),

          if (widget.post.videoUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: (controller != null && controller!.value.isInitialized)
                  ? AspectRatio(
                      aspectRatio: controller!.value.aspectRatio,
                      child: Stack(
                        children: [
                          VideoPlayer(controller!),

                          /// Play / Pause button
                          Center(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  controller!.value.isPlaying
                                      ? controller!.pause()
                                      : controller!.play();
                                });
                              },
                              child: Icon(
                                controller!.value.isPlaying
                                    ? Icons.pause_circle
                                    : Icons.play_circle,
                                color: Colors.white,
                                size: 60,
                              ),
                            ),
                          ),

                          Positioned(
                            bottom: 10,
                            right: 20,
                            child: IconButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        FullScreenVideo(controller: controller!),
                                  ),
                                );
                              },
                              icon: Icon(
                                Icons.fullscreen,
                                color: Colors.white,
                                size: 40,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Container(
                      height: 220,
                      width: double.infinity,
                      color: Colors.black,
                      child: const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    ),
            ),

          const SizedBox(height: 12),

          /// ================= ACTIONS =================
          Row(
            children: [
              _iconText(Icons.favorite_border, "0"),
              const SizedBox(width: 14),
              _iconText(Icons.comment_outlined, "0"),
              const SizedBox(width: 14),
              _iconText(Icons.share_outlined, "0"),

              const Spacer(),

              Icon(Icons.bookmark_border, color: Colors.grey.shade700),
            ],
          ),
        ],
      ),
    );
  }

  Widget _iconText(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade700),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
      ],
    );
  }
}
