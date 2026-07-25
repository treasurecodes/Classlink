import 'package:classlink/controllers/comment_controller.dart';
import 'package:classlink/data/models/post_model.dart';
import 'package:classlink/screens/full_screen_video.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class PostView extends StatefulWidget {
  final PostModel post;

  const PostView({super.key, required this.post});

  @override
  State<PostView> createState() => _PostViewState();
}

class _PostViewState extends State<PostView>
    with SingleTickerProviderStateMixin {
  final TextEditingController _commentController = TextEditingController();
  final CommentController commentCtrl = Get.find<CommentController>();

  VideoPlayerController? controller;

  bool isLiked = false;
  bool isLiking = false;
  int likesCount = 0;

  bool showHeart = false;
  bool heartAnimationShowsLiked = true;

  late AnimationController _heartAnimController;
  late Animation<double> _heartScale;
  late Animation<double> _heartOpacity;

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
      duration: const Duration(milliseconds: 450),
    );

    _heartScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.6,
          end: 1.2,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 60,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.2,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 40,
      ),
    ]).animate(_heartAnimController);

    _heartOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _heartAnimController, curve: Curves.easeOut),
    );

    _loadLikeState();
  }

  @override
  void dispose() {
    controller?.dispose();
    _commentController.dispose();
    _heartAnimController.dispose();
    super.dispose();
  }

  Future<void> _loadLikeState() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) return;

      final postRef = FirebaseFirestore.instance
          .collection('posts')
          .doc(widget.post.id);

      final likeRef = postRef.collection('likes').doc(currentUser.uid);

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

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final postRef = FirebaseFirestore.instance
        .collection('posts')
        .doc(widget.post.id);

    final likeRef = postRef.collection('likes').doc(currentUser.uid);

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
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final likeSnap = await transaction.get(likeRef);

        if (likeSnap.exists) {
          transaction.delete(likeRef);
          transaction.update(postRef, {
            'likes_count': FieldValue.increment(-1),
          });
        } else {
          transaction.set(likeRef, {
            'user_id': currentUser.uid,
            'created_at': DateTime.now().toIso8601String(),
          });
          transaction.update(postRef, {'likes_count': FieldValue.increment(1)});
        }
      });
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
                child: Icon(
                  heartAnimationShowsLiked
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: heartAnimationShowsLiked ? Colors.red : Colors.white,
                  size: 95,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _sendComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    await commentCtrl.addCommennt(postId: widget.post.id, text: text);

    _commentController.clear();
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

  Widget _buildCommentButton() {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('posts')
          .doc(widget.post.id)
          .snapshots(),
      builder: (context, snapshot) {
        final commentCount =
            (snapshot.data?.data()?['comments_count'] ?? 0) as int;

        return _iconText(
          Icons.comment_outlined,
          '$commentCount',
          color: Colors.grey.shade700,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;

    return Scaffold(
      appBar: AppBar(title: Text("${post.fullName}'s Post")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Container(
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
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundImage: post.profileImage.isNotEmpty
                        ? NetworkImage(post.profileImage)
                        : null,
                    child: post.profileImage.isEmpty
                        ? const Icon(Icons.person)
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.fullName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "@${post.username}",
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              GestureDetector(
                onDoubleTap: _handleDoubleTapLike,
                child: Stack(
                  children: [
                    Text(
                      post.content,
                      style: const TextStyle(fontSize: 15, height: 1.5),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              if (post.imageUrl.isNotEmpty)
                GestureDetector(
                  onDoubleTap: _handleDoubleTapLike,
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.network(
                          post.imageUrl,
                          height: 350,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      if (showHeart)
                        Positioned.fill(child: _buildAnimatedHeart()),
                    ],
                  ),
                ),

              if (post.videoUrl.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: controller != null && controller!.value.isInitialized
                      ? AspectRatio(
                          aspectRatio: controller!.value.aspectRatio,
                          child: Stack(
                            children: [
                              GestureDetector(
                                onDoubleTap: _handleDoubleTapLike,
                                child: SizedBox.expand(
                                  child: VideoPlayer(controller!),
                                ),
                              ),

                              if (showHeart)
                                Positioned.fill(child: _buildAnimatedHeart()),

                              if (!showHeart)
                                Positioned.fill(
                                  child: Center(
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
                                        size: 64,
                                      ),
                                    ),
                                  ),
                                ),

                              Positioned(
                                bottom: 10,
                                right: 10,
                                child: IconButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => FullScreenVideo(
                                          controller: controller!,
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.fullscreen,
                                    color: Colors.white,
                                    size: 36,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : Container(
                          height: 240,
                          width: double.infinity,
                          color: Colors.black,
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          ),
                        ),
                ),

              const SizedBox(height: 12),

              Row(
                children: [
                  GestureDetector(
                    onTap: _toggleLike,
                    child: _iconText(
                      isLiked ? Icons.favorite : Icons.favorite_border,
                      '$likesCount',
                      color: isLiked ? Colors.red : Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(width: 14),
                  StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                    stream: FirebaseFirestore.instance
                        .collection('posts')
                        .doc(post.id)
                        .snapshots(),
                    builder: (context, snapshot) {
                      final commentCount =
                          (snapshot.data?.data()?['comments_count'] ?? 0)
                              as int;

                      return _iconText(
                        Icons.comment_outlined,
                        '$commentCount',
                        color: Colors.grey.shade700,
                      );
                    },
                  ),
                  const SizedBox(width: 14),
                  _iconText(
                    Icons.share_outlined,
                    "0",
                    color: Colors.grey.shade700,
                  ),
                  const Spacer(),
                  Icon(Icons.bookmark_border, color: Colors.grey.shade700),
                ],
              ),

              const SizedBox(height: 18),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _commentController,
                        decoration: InputDecoration(
                          hintText: "Write a comment...",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Obx(() {
                      return IconButton(
                        onPressed: commentCtrl.isSending.value
                            ? null
                            : _sendComment,
                        icon: commentCtrl.isSending.value
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.send),
                      );
                    }),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('posts')
                    .doc(post.id)
                    .collection('comments')
                    .orderBy('created_at', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return const Center(child: Text("Error loading comments"));
                  }

                  final comments = snapshot.data?.docs ?? [];

                  if (comments.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: const Text(
                        "No comments yet. Be the first to comment!",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    );
                  }

                  return ListView.separated(
                    itemCount: comments.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final comment = comments[index].data();
                      final image = comment['profile_image'] ?? '';
                      final fullName = comment['full_name'] ?? '';
                      final username = comment['username'] ?? '';
                      final text = comment['text'] ?? '';
                      final createdAt = comment['created_at'] ?? '';
                      final commentUserId = comment['user_id'] ?? '';
                      final isAuthor = commentUserId == post.userId;

                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundImage: image.toString().isNotEmpty
                                  ? NetworkImage(image)
                                  : null,
                              child: image.toString().isEmpty
                                  ? const Icon(Icons.person, size: 18)
                                  : null,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Wrap(
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          spacing: 6,
                                          children: [
                                            Text(
                                              fullName,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            if (isAuthor)
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 2,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: Colors.blue
                                                      .withOpacity(0.12),
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                                child: const Text(
                                                  'Author',
                                                  style: TextStyle(
                                                    color: Colors.blue,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        timeAgoFromIso(createdAt),
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '@$username',
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(text),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _iconText(IconData icon, String text, {required Color color}) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(color: color, fontSize: 12)),
      ],
    );
  }
}
