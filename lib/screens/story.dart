import 'dart:async';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:classlink/data/models/post_model.dart';
import 'package:classlink/widgets/post_view.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:classlink/widgets/story_progressbar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class Story extends StatefulWidget {
  final String userId;

  const Story({super.key, required this.userId});

  @override
  State<Story> createState() => _StoryState();
}

class _StoryState extends State<Story> {
  int currentIndex = 0;
  bool isLoading = true;
  List<Map<String, dynamic>> activeStories = [];
  VideoPlayerController? _videoController;
  bool isVideoLoading = false;
  String? videoError;
  bool _isSwitchingStory = false;
  String? _currentVideoUrl;
  int _videoLoadToken = 0;
  bool _isOpeningPost = false;

  @override
  void initState() {
    super.initState();
    loadStories();
  }

  Future<void> _disposeCurrentVideo() async {
    final oldController = _videoController;
    _videoController = null;
    _currentVideoUrl = null;

    if (oldController != null) {
      try {
        await oldController.pause();
      } catch (_) {}

      try {
        await oldController.dispose();
      } catch (_) {}
    }
  }

  Future<void> _togglePlayPause() async {
    final controller = _videoController;
    if (controller == null || !controller.value.isInitialized) return;

    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      await controller.play();
    }

    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _videoController?.pause();
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> loadStories() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.userId)
        .collection('stories')
        .orderBy('created_at')
        .get();

    final now = DateTime.now().toIso8601String();

    final stories = snapshot.docs
        .map((doc) {
          final data = doc.data();
          data['doc_id'] = doc.id;
          return data;
        })
        .where(
          (data) => (data['expires_at'] ?? '').toString().compareTo(now) > 0,
        )
        .toList();

    for (final story in stories) {
      if (story['type'] == 'image' &&
          (story['media_url'] ?? '').toString().isNotEmpty) {
        await precacheImage(
          CachedNetworkImageProvider(story['media_url']),
          context,
        );
      }
    }

    if (!mounted) return;

    if (stories.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Get.back();
        Get.snackbar('No story', 'No active story yet');
      });
      return;
    }
    setState(() {
      activeStories = stories;
      isLoading = false;
    });

    await loadCurrentStoryVideo();
    await markCurrentStoryAsViewed();
  }

  Future<void> loadCurrentStoryVideo() async {
    if (activeStories.isEmpty || currentIndex >= activeStories.length) return;

    final story = activeStories[currentIndex];
    final type = story['type'] ?? 'text';
    final mediaUrl = (story['media_url'] ?? '').toString();

    final int token = ++_videoLoadToken;

    videoError = null;

    await _disposeCurrentVideo();

    if (type != 'video' || mediaUrl.isEmpty) {
      if (mounted) {
        setState(() {
          isVideoLoading = false;
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        isVideoLoading = true;
      });
    }

    try {
      final controller = VideoPlayerController.networkUrl(Uri.parse(mediaUrl));

      await controller.initialize();

      if (!mounted || token != _videoLoadToken) {
        await controller.dispose();
        return;
      }

      await controller.setLooping(true);
      await controller.play();

      _videoController = controller;
      _currentVideoUrl = mediaUrl;

      if (mounted) {
        setState(() {
          isVideoLoading = false;
        });
      }
    } catch (e) {
      if (!mounted || token != _videoLoadToken) return;

      videoError = e.toString();

      if (mounted) {
        setState(() {
          isVideoLoading = false;
        });
      }
    }
  }

  String timeAgoFromIso(String isoString) {
    final date = DateTime.tryParse(isoString);
    if (date == null) return '';

    final diff = DateTime.now().difference(date);

    if (diff.inMinutes < 1) return 'just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  Future<void> nextStory() async {
    if (_isSwitchingStory) return;
    _isSwitchingStory = true;

    try {
      if (currentIndex < activeStories.length - 1) {
        final nextIndex = currentIndex + 1;

        await _disposeCurrentVideo();

        if (!mounted) return;
        setState(() {
          currentIndex = nextIndex;
        });

        await loadCurrentStoryVideo();
        await markCurrentStoryAsViewed();
      } else {
        await _disposeCurrentVideo();
        if (mounted) Navigator.pop(context);
      }
    } finally {
      _isSwitchingStory = false;
    }
  }

  Future<void> previousStory() async {
    if (_isSwitchingStory) return;
    _isSwitchingStory = true;

    try {
      if (currentIndex > 0) {
        final prevIndex = currentIndex - 1;

        await _disposeCurrentVideo();

        if (!mounted) return;
        setState(() {
          currentIndex = prevIndex;
        });

        await loadCurrentStoryVideo();
        await markCurrentStoryAsViewed();
      }
    } finally {
      _isSwitchingStory = false;
    }
  }

  Future<void> markCurrentStoryAsViewed() async {
    if (activeStories.isEmpty || currentIndex >= activeStories.length) return;
    final viewer = FirebaseAuth.instance.currentUser;
    if (viewer == null) return;
    final story = activeStories[currentIndex];
    final ownerUserId = widget.userId;
    final storyId = (story['doc_id'] ?? '').toString();

    if (storyId.isEmpty) return;
    if (viewer.uid == ownerUserId) return;
    final firestore = FirebaseFirestore.instance;
    final viewerUserDoc = await firestore
        .collection('users')
        .doc(viewer.uid)
        .get();
    final viewerData = viewerUserDoc.data() ?? {};
    final storyRef = firestore
        .collection('users')
        .doc(ownerUserId)
        .collection('stories')
        .doc(storyId);

    final viewerRef = storyRef.collection('viewers').doc(viewer.uid);
    await firestore.runTransaction((transaction) async {
      final existingViewer = await transaction.get(viewerRef);
      if (existingViewer.exists) {
        return;
      }

      transaction.set(viewerRef, {
        'viewer_id': viewer.uid,
        'full_name': viewerData['full_name'] ?? '',
        'username': viewerData['username'] ?? '',
        'profile_image': viewerData['profile_image'] ?? '',
        'viewed_at': DateTime.now().toIso8601String(),
      });

      transaction.update(storyRef, {'views_count': FieldValue.increment(1)});
    });

    setState(() {
      activeStories[currentIndex]['views_count'] =
          (activeStories[currentIndex]['views_count'] ?? 0) + 1;
    });
  }

  void showStoryViewers() {
    if (activeStories.isEmpty || currentIndex >= activeStories.length) return;

    final story = activeStories[currentIndex];
    final storyId = (story['doc_id'] ?? '').toString();

    if (storyId.isEmpty) return;

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SizedBox(
          height: 400,
          child: StreamBuilder(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(widget.userId)
                .collection('stories')
                .doc(storyId)
                .collection('viewers')
                .orderBy('viewed_at', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                );
              }
              if (snapshot.hasError) {
                return const Center(
                  child: Text(
                    'Failed to load viewers',
                    style: TextStyle(color: Colors.white),
                  ),
                );
              }

              final viewers = snapshot.data?.docs ?? [];

              if (viewers.isEmpty) {
                return const Center(
                  child: Text(
                    'No viewers yet',
                    style: TextStyle(color: Colors.white),
                  ),
                );
              }

              return Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF111111),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 14),

                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Viewed by',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        itemCount: viewers.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final viewer =
                              viewers[index].data() as Map<String, dynamic>;
                          final image = viewer['profile_image'] ?? '';
                          final fullName = viewer['full_name'] ?? '';
                          final username = viewer['username'] ?? '';

                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1C1C1E),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.06),
                              ),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: Colors.grey.shade700,
                                  backgroundImage: image.toString().isNotEmpty
                                      ? NetworkImage(image)
                                      : null,
                                  child: image.toString().isEmpty
                                      ? const Icon(
                                          Icons.person,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 12),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        fullName,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '@$username',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildStoryBackground({
    required String type,
    required String mediaUrl,
    required Color bgColor,
  }) {
    if (type == 'image' && mediaUrl.isNotEmpty) {
      return Stack(
        fit: StackFit.expand,
        children: [
          ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
            child: CachedNetworkImage(
              imageUrl: mediaUrl,
              fit: BoxFit.cover,
              fadeInDuration: Duration.zero,
              fadeOutDuration: Duration.zero,
              placeholder: (context, url) => Container(color: Colors.black),
              errorWidget: (context, url, error) =>
                  Container(color: Colors.black),
            ),
          ),
          Container(color: Colors.black.withOpacity(0.25)),
          Center(
            child: CachedNetworkImage(
              imageUrl: mediaUrl,
              fit: BoxFit.contain,
              fadeInDuration: Duration.zero,
              fadeOutDuration: Duration.zero,
              placeholder: (context, url) => Container(
                color: Colors.black,
                child: const Center(
                  child: Icon(Icons.broken_image, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (type == 'video') {
      final controller = _videoController;

      if (isVideoLoading) {
        return Container(
          color: Colors.black,
          child: const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        );
      }

      if (videoError != null) {
        return Container(
          color: Colors.black,
          child: Center(
            child: Text(
              videoError!,
              style: const TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ),
        );
      }

      if (controller != null && controller.value.isInitialized) {
        return GestureDetector(
          onTap: _togglePlayPause,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                color: Colors.black,
                width: double.infinity,
                height: double.infinity,
                child: Center(
                  child: AspectRatio(
                    aspectRatio: controller.value.aspectRatio,
                    child: VideoPlayer(controller),
                  ),
                ),
              ),
              if (!controller.value.isPlaying)
                Container(
                  decoration: const BoxDecoration(
                    color: Colors.black45,
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(14),
                  child: const Icon(
                    Icons.play_arrow,
                    color: Colors.white,
                    size: 42,
                  ),
                ),
              // if (controller.value.isPlaying)
              //   Positioned(
              //     right: 20,
              //     bottom: 20,
              //     child: Container(
              //       decoration: BoxDecoration(
              //         color: Colors.black45,
              //         borderRadius: BorderRadius.circular(20),
              //       ),
              //       padding: const EdgeInsets.all(8),
              //       child: const Icon(
              //         Icons.pause,
              //         color: Colors.white,
              //         size: 22,
              //       ),
              //     ),
              //   ),
            ],
          ),
        );
      }
    }

    return Container(color: bgColor);
  }

  Future<void> _openSharedPost(String postId) async {
    if (_isOpeningPost) return;
    setState(() => _isOpeningPost = true);
    try {
      final doc = await FirebaseFirestore.instance
          .collection('posts')
          .doc(postId)
          .get();
      if (!mounted) return;
      if (!doc.exists) {
        Get.snackbar('Unavailable', 'This post no longer exists');
      }

      final post = PostModel.fromMap(doc.data() as Map<String, dynamic>);
      // pause the story's video (if any) while viewing the post
      await _videoController?.pause();
      Get.to(() => PostView(post: post));
    } catch (e) {
      Get.snackbar('Error', 'Could not load post');
    }finally{
      if(mounted) setState(() => _isOpeningPost = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    if (currentIndex >= activeStories.length) {
      currentIndex = 0;
    }

    final story = activeStories[currentIndex];

    final profileImage = story['profile_image'] ?? '';
    final fullName = story['full_name'] ?? '';
    final createdAt = story['created_at'] ?? '';
    final type = story['type'] ?? 'text';
    final text = story['text'] ?? '';
    final mediaUrl = story['media_url'] ?? '';
    final backgroundColor = story['background_color'] ?? '0xFF1E4FFF';

    final isSharedPost = story['is_shared_post'] == true;
    final sharedPostId = (story['shared_post_id'] ?? '').toString();
    final sharedPostOwnerUsername = story['shared_post_owner_name'] ?? '';

    final currentUser = FirebaseAuth.instance.currentUser;
    final isOwner = currentUser?.uid == widget.userId;
    final viewsCount = story['views_count'] ?? 0;
    Color bgColor = const Color(0xff1E4FFF);
    try {
      bgColor = Color(int.parse(backgroundColor));
    } catch (_) {}

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: _buildStoryBackground(
              type: type,
              mediaUrl: mediaUrl,
              bgColor: bgColor,
            ),
          ),

          Positioned(
            top: 15,
            left: 10,
            right: 10,
            child: SafeArea(
              child: StoryProgressbar(
                total: activeStories.length,
                currentIndex: currentIndex + 1,
              ),
            ),
          ),

          Positioned(
            top: 85,
            left: 20,
            right: 20,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 23,
                  backgroundColor: Colors.grey.shade300,
                  backgroundImage: profileImage.isNotEmpty
                      ? NetworkImage(profileImage)
                      : null,
                  child: profileImage.isEmpty
                      ? const Icon(Icons.person, color: Colors.white)
                      : null,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fullName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      timeAgoFromIso(createdAt),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                const Icon(Icons.more_horiz, color: Colors.white),
              ],
            ),
          ),

          if (isSharedPost && sharedPostId.isNotEmpty)
            Positioned(
              bottom: 90,
              left: 20,
              right: 20,
              child: GestureDetector(
                onTap: () => _openSharedPost(sharedPostId),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black45,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.grid_view_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "View post by @$sharedPostOwnerUsername",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          if (type == 'text')
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                  ),
                ),
              ),
            ),

          if ((type == 'image' || type == 'video') &&
              text.toString().isNotEmpty)
            Positioned(
              bottom: 140,
              left: 20,
              right: 20,
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

          Positioned.fill(
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: previousStory,
                    behavior: HitTestBehavior.translucent,
                    child: const SizedBox.expand(),
                  ),
                ),

                const Expanded(flex: 6, child: SizedBox.expand()),

                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: nextStory,
                    behavior: HitTestBehavior.translucent,
                    child: const SizedBox.expand(),
                  ),
                ),
              ],
            ),
          ),
          if (isOwner)
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: showStoryViewers,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.remove_red_eye,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$viewsCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
