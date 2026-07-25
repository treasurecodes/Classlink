import 'package:classlink/controllers/user_controller.dart';
import 'package:classlink/screens/full_screen_video.dart';
import 'package:classlink/screens/others_profile.dart';
import 'package:classlink/screens/story.dart';
import 'package:classlink/widgets/post_view.dart';
import 'package:classlink/widgets/sharesheet.dart';
import 'package:classlink/widgets/story_avatar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:classlink/data/models/post_model.dart';
import 'package:classlink/data/models/user_model.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class PostCard extends StatefulWidget {
  final PostModel post;
  final UserModel user;

  const PostCard({super.key, required this.post, required this.user});

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard>
    with SingleTickerProviderStateMixin {
  static const Color primaryBlue = Color(0xFF0044FF);
  static const double mediaAspectRatio = 4 / 5; // Instagram-style portrait crop
  VideoPlayerController? controller;
  bool isMuted = false;

  bool isLiked = false;
  bool isLiking = false;
  int likesCount = 0;

  bool showHeart = false;
  bool heartAnimationShowsLiked = true;

  late AnimationController _heartAnimController;
  late Animation<double> _heartScale;
  late Animation<double> _heartOpacity;
  bool isBookmarked = false;
  bool isBookmarking = false;
  bool get _currentUserIsTagged =>
      widget.post.taggedUsers.any((f) => f['id'] == widget.user.id);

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

    _heartAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );

    _heartScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.5,
          end: 1.25,
        ).chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 70,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.25,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 30,
      ),
    ]).animate(_heartAnimController);

    _heartOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _heartAnimController, curve: Curves.easeOut),
    );

    _loadLikeState();
    _loadBookmarkState();
  }

  Future<void> _loadBookmarkState() async {
    final currentUserId = Get.find<UserController>().user.value!.id;
    final bookmarkDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(currentUserId)
        .collection('bookmarks')
        .doc(widget.post.id)
        .get();
    if (!mounted) return;
    setState(() {
      isBookmarked = bookmarkDoc.exists;
    });
  }

  Future<void> _toggleBookmark() async {
    if (isBookmarking) return;

    final currentUserId = Get.find<UserController>().user.value!.id;
    final bookmarkRef = FirebaseFirestore.instance
        .collection('users')
        .doc(currentUserId)
        .collection('bookmarks')
        .doc(widget.post.id);

    setState(() {
      isBookmarking = true;
      isBookmarked = !isBookmarked;
    });

    try {
      if (isBookmarked) {
        await bookmarkRef.set({
          'postId': widget.post.id,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await bookmarkRef.delete();
      }
    } catch (e) {
      setState(() {
        isBookmarked = !isBookmarked;
      });
      Get.snackbar("Error", "Could not update bookmark");
    }

    if (mounted) {
      setState(() {
        isBookmarking = false;
      });
    }
  }

  Future<void> _loadLikeState() async {
    try {
      final postRef = FirebaseFirestore.instance
          .collection('posts')
          .doc(widget.post.id);

      final likeRef = postRef.collection('likes').doc(widget.user.id);

      final results = await Future.wait([postRef.get(), likeRef.get()]);

      final postDoc = results[0] as DocumentSnapshot<Map<String, dynamic>>;
      final likeDoc = results[1] as DocumentSnapshot<Map<String, dynamic>>;

      if (!mounted) return;

      setState(() {
        likesCount = (postDoc.data()?['likes_count'] ?? 0) as int;
        isLiked = likeDoc.exists;
      });
    } catch (_) {}
  }

  Future<void> _toggleLike() async {
    if (isLiking) return;

    final postRef = FirebaseFirestore.instance
        .collection('posts')
        .doc(widget.post.id);
    final likeRef = postRef.collection('likes').doc(widget.user.id);

    final previousLiked = isLiked;
    final previousCount = likesCount;

    setState(() {
      isLiking = true;
      if (isLiked) {
        isLiked = false;
        if (likesCount > 0) likesCount--;
      } else {
        isLiked = true;
        likesCount++;
      }
    });

    try {
      bool didLike = false;

      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final likeSnap = await transaction.get(likeRef);

        if (likeSnap.exists) {
          transaction.delete(likeRef);
          transaction.update(postRef, {
            'likes_count': FieldValue.increment(-1),
          });
        } else {
          transaction.set(likeRef, {
            'user_id': widget.user.id,
            'created_at': DateTime.now().toIso8601String(),
          });
          transaction.update(postRef, {'likes_count': FieldValue.increment(1)});
          didLike = true;
        }
      });

      // Fire-and-forget notification — only when liking (not unliking),
      // and never notify yourself for liking your own post
      if (didLike && widget.post.userId != widget.user.id) {
        final notifRef = FirebaseFirestore.instance
            .collection('users')
            .doc(widget.post.userId)
            .collection('notifications')
            .doc(
              'like_${widget.post.id}_${widget.user.id}',
            ); // deterministic ID

        notifRef.set({
          'id': notifRef.id,
          'type': 'like',
          'post_id': widget.post.id,
          'from_user_id': widget.user.id,
          'from_user_name': widget.user.fullName,
          'from_user_image': widget.user.profileImage,
          'is_read': false,
          'created_at': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLiked = previousLiked;
        likesCount = previousCount;
      });
      Get.snackbar('Error', 'Could not update like');
    } finally {
      if (mounted) {
        setState(() {
          isLiking = false;
        });
      }
    }
  }

  Future<void> _handleDoubleTapLike() async {
    final willLike = !isLiked;

    setState(() {
      heartAnimationShowsLiked = willLike;
      showHeart = true;
    });

    await _toggleLike();

    _heartAnimController.stop();
    _heartAnimController.reset();
    await _heartAnimController.forward();
    await Future.delayed(const Duration(milliseconds: 250));

    if (mounted) {
      setState(() {
        showHeart = false;
      });
    }
  }

  void _toggleMute() {
    final c = controller;
    if (c == null) return;
    setState(() {
      isMuted = !isMuted;
      c.setVolume(isMuted ? 0 : 1);
    });
  }

  void openPostView() {
    Get.to(() => PostView(post: widget.post));
  }

  void openProfile() {
    final currentUserId = widget.user.id;
    final postUserId = widget.post.userId;

    if (currentUserId == postUserId) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OthersProfile(userId: widget.post.userId),
      ),
    );
  }

  @override
  void dispose() {
    controller?.dispose();
    _heartAnimController.dispose();
    super.dispose();
  }

  String _timeAgo(Timestamp? ts) {
    if (ts == null) return '';
    final diff = DateTime.now().difference(ts.toDate());
    if (diff.inSeconds < 60) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return '${(diff.inDays / 7).floor()}w';
  }

  @override
  Widget build(BuildContext context) {
    final hasText = widget.post.content.trim().isNotEmpty;
    final hasImage = widget.post.imageUrl.isNotEmpty;
    final hasVideo = widget.post.videoUrl.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFECEEF2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            if (hasText) _buildContentText(),
            _buildTaggedLine(),
            if (hasImage) _buildImageMedia(),
            if (hasVideo) _buildVideoMedia(),
            _buildEngagementSummary(),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: Divider(height: 1, color: Color(0xFFF0F1F4)),
            ),
            _buildActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 8, 6),
      child: Row(
        children: [
          StoryAvatar(
            userId: widget.post.userId,
            imageUrl: widget.post.profileImage,
            radius: 23,
            onTap: () async {
              final result = await Get.to(
                () => Story(userId: widget.post.userId),
              );
              if (result == 'no_story') {
                Get.snackbar('No story', 'No active story yet');
              }
            },
          ),
          const SizedBox(width: 11),
          Expanded(
            child: GestureDetector(
              onTap: openProfile,
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          widget.post.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: Color(0xFF101828),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        _visibilityIcon(widget.post.visibility),
                        size: 13,
                        color: Colors.grey.shade400,
                      ),
                      if (_currentUserIsTagged) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: primaryBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            "TAGGED",
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: primaryBlue,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          "@${widget.post.username}",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Text(
                        "  ·  ${_timeAgo(widget.post.createdAt)}",
                        style: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.more_horiz_rounded, color: Colors.grey.shade400),
            splashRadius: 20,
          ),
        ],
      ),
    );
  }

  IconData _visibilityIcon(String visibility) {
    final value = visibility.toLowerCase();
    if (value.contains('private')) return Icons.lock_outline_rounded;
    if (value.contains('department')) return Icons.groups_outlined;
    if (value.contains('school')) return Icons.school_outlined;
    return Icons.public_rounded;
  }

  Widget _buildTaggedLine() {
    final tagged = widget.post.taggedUsers;
    if (tagged.isEmpty) return const SizedBox.shrink();

    final names = tagged
        .map((f) => f['full_name'] ?? '')
        .where((n) => n.toString().isNotEmpty)
        .toList();
    if (names.isEmpty) return const SizedBox.shrink();

    String label;
    if (names.length == 1) {
      label = "with ${names[0]}";
    } else if (names.length == 2) {
      label = "with ${names[0]} and ${names[1]}";
    } else {
      label = "with ${names[0]}, ${names[1]} and ${names.length - 2} more";
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
      child: Row(
        children: [
          Icon(
            Icons.people_alt_rounded,
            size: 14,
            color: primaryBlue.withOpacity(0.7),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: primaryBlue.withOpacity(0.85),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentText() {
    return GestureDetector(
      onTap: openPostView,
      onDoubleTap: _handleDoubleTapLike,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
        child: Text(
          widget.post.content,
          style: const TextStyle(
            fontSize: 15,
            height: 1.45,
            color: Color(0xFF1D2939),
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildImageMedia() {
    return GestureDetector(
      onTap: openPostView,
      onDoubleTap: _handleDoubleTapLike,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Stack(
          children: [
            Hero(
              tag: widget.post.imageUrl,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: mediaAspectRatio, // fixed, same for every post
                  child: Image.network(
                    widget.post.imageUrl,
                    fit: BoxFit.cover, // crops to fill, never distorts
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: Colors.grey.shade100,
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey.shade100,
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: Colors.grey.shade400,
                          size: 36,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            if (showHeart) Positioned.fill(child: _buildAnimatedHeart()),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoMedia() {
    final c = controller;
    final isReady = c != null && c.value.isInitialized;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AspectRatio(
          aspectRatio: mediaAspectRatio,
          child: Container(
            color: Colors.black,
            child: isReady
                ? LayoutBuilder(
                    builder: (context, constraints) {
                      // Scale the button relative to the box, capped so it
                      // never looks oversized on narrow/tall video cards
                      final shortestSide =
                          constraints.maxWidth < constraints.maxHeight
                          ? constraints.maxWidth
                          : constraints.maxHeight;
                      final buttonSize = (shortestSide * 0.16).clamp(
                        36.0,
                        52.0,
                      );
                      final iconSize = buttonSize * 0.5;

                      return Stack(
                        alignment: Alignment.center,
                        fit: StackFit.expand,
                        children: [
                          GestureDetector(
                            onTap: openPostView,
                            onDoubleTap: _handleDoubleTapLike,
                            child: FittedBox(
                              fit: BoxFit.cover,
                              child: SizedBox(
                                width: c.value.size.width,
                                height: c.value.size.height,
                                child: VideoPlayer(c),
                              ),
                            ),
                          ),

                          if (showHeart)
                            Positioned.fill(child: _buildAnimatedHeart()),

                          if (!showHeart)
                            Center(
                              // 👈 this one line fixes it
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    c.value.isPlaying ? c.pause() : c.play();
                                  });
                                },
                                child: AnimatedOpacity(
                                  duration: const Duration(milliseconds: 200),
                                  opacity: c.value.isPlaying ? 0 : 1,
                                  child: Container(
                                    width: buttonSize,
                                    height: buttonSize,
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.3),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.5),
                                        width: 1,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.play_arrow_rounded,
                                      color: Colors.white,
                                      size: iconSize,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                          // mute toggle
                          Positioned(
                            left: 10,
                            bottom: 10,
                            child: GestureDetector(
                              onTap: _toggleMute,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.4),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isMuted
                                      ? Icons.volume_off_rounded
                                      : Icons.volume_up_rounded,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ),

                          // fullscreen
                          Positioned(
                            right: 10,
                            bottom: 10,
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        FullScreenVideo(controller: c),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.4),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.fullscreen_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),

                          // thin progress bar
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: VideoProgressIndicator(
                              c,
                              allowScrubbing: true,
                              padding: EdgeInsets.zero,
                              colors: VideoProgressColors(
                                playedColor: primaryBlue,
                                bufferedColor: Colors.white24,
                                backgroundColor: Colors.white10,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  )
                : const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildEngagementSummary() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Row(
        children: [
          if (likesCount > 0) ...[
            Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.favorite, color: Colors.white, size: 10),
            ),
            const SizedBox(width: 6),
            Text(
              "${_formatCount(likesCount)}",
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const Spacer(),
          _buildCommentSummary(),
        ],
      ),
    );
  }

  Widget _buildCommentSummary() {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('posts')
          .doc(widget.post.id)
          .snapshots(),
      builder: (context, snapshot) {
        final commentCount =
            (snapshot.data?.data()?['comments_count'] ?? 0) as int;

        if (commentCount == 0) return const SizedBox.shrink();

        return GestureDetector(
          onTap: openPostView,
          child: Text(
            "${_formatCount(commentCount)} comments",
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      },
    );
  }

  Widget _buildActions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 4, 10, 8),
      child: Row(
        children: [
          _buildActionButton(
            icon: isLiked
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            label: "Like",
            color: isLiked ? Colors.red : Colors.grey.shade700,
            activeBg: isLiked ? Colors.red.withOpacity(0.08) : null,
            onTap: _toggleLike,
          ),
          _buildActionButton(
            icon: Icons.mode_comment_outlined,
            label: "Comment",
            color: Colors.grey.shade700,
            onTap: openPostView,
          ),
          _buildActionButton(
            icon: Icons.ios_share_rounded,
            label: "Share",
            color: Colors.grey.shade700,
            onTap: () {
              Get.bottomSheet(
                ShareSheet(post: widget.post),
                isScrollControlled: true,
                backgroundColor: Colors.white,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
              );
            },
          ),
          const Spacer(),
          IconButton(
            onPressed: _toggleBookmark,
            icon: Icon(
              isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: isBookmarked ? primaryBlue : Colors.grey.shade700,
              size: 23,
            ),
            splashRadius: 22,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    Color? activeBg,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: activeBg,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedHeart() {
    return IgnorePointer(
      child: Center(
        child: AnimatedBuilder(
          animation: _heartAnimController,
          builder: (context, child) {
            return Opacity(
              opacity: _heartOpacity.value,
              child: Transform.scale(
                scale: _heartScale.value,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.18),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    heartAnimationShowsLiked
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: heartAnimationShowsLiked ? Colors.red : Colors.white,
                    size: 82,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String _formatCount(int value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
    return value.toString();
  }
}
