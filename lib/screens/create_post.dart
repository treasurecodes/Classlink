import 'package:classlink/controllers/post_controller.dart';
import 'package:classlink/controllers/user_controller.dart';
import 'package:classlink/data/models/user_model.dart';
import 'package:classlink/widgets/video_preview_player.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CreatePost extends StatefulWidget {
  const CreatePost({super.key});

  @override
  State<CreatePost> createState() => _CreatePostState();
}

class _CreatePostState extends State<CreatePost> {
  final PostController postControllerX = Get.find<PostController>();
  final UserController userController = Get.find<UserController>();
  final TextEditingController postController = TextEditingController();

  final List<Map<String, dynamic>> taggedFriends = [];
  static const Color primaryBlue = Color(0xFF0044FF);

  @override
  void initState() {
    super.initState();
  }

 void post() async {
  final user = userController.user.value;
  if (user == null) return;

  final hasCaption = postController.text.trim().isNotEmpty;
  final hasMedia = postControllerX.mediaUrl.value.isNotEmpty;

  if (!hasCaption && !hasMedia) {
    Get.snackbar("Empty Post", "Add a caption or attach a photo/video");
    return;
  }

  try {
    await postControllerX.createPost(
      content: postController.text.trim(),
      imageUrl: postControllerX.mediaType.value == 'image'
          ? postControllerX.mediaUrl.value
          : '',
      videoUrl: postControllerX.mediaType.value == 'video'
          ? postControllerX.mediaUrl.value
          : '',
      user: {
        "id": user.id,
        "full_name": user.fullName,
        "username": user.username,
        "profile_image": user.profileImage,
        "department_id": user.departmentId,
        "department_name": user.departmentName,
        "university_id": user.universityId,
        "university_name": user.universityName,
      },
      taggedUsers: taggedFriends,
    );

    postController.clear();
    if (!mounted) return;
    Navigator.pop(context);
    Get.snackbar("Success", "Post created successfully");
  } catch (e, stack) {
    debugPrint("❌ createPost failed: $e");
    debugPrint(stack.toString());
    Get.snackbar("Error", "Could not create post: $e");
  }
}

  void _openTagFriendsSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _TagFriendsSheet(
        currentlyTagged: taggedFriends,
        onDone: (selected) {
          setState(() {
            taggedFriends
              ..clear()
              ..addAll(selected);
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final user = userController.user.value;

      if (user == null) {
        return const Center(child: CircularProgressIndicator());
      }
      return Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF5F7FA),
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            onPressed: () {
              Navigator.pop(context); // Navigate back
            },
            icon: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade500, width: 1),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(Icons.arrow_back_ios_outlined),
            ),
          ),
          title: Text(
            "New Post",
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 27,
                      backgroundImage:
                          (user.profileImage.isNotEmpty &&
                              user.profileImage.startsWith('http'))
                          ? NetworkImage(user.profileImage)
                          : null,
                      child:
                          (user.profileImage.isEmpty ||
                              !user.profileImage.startsWith('http'))
                          ? const Icon(Icons.person, color: Colors.grey)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.fullName,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: primaryBlue.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Text(
                              "PUBLIC",
                              style: TextStyle(
                                fontSize: 10,
                                color: primaryBlue,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: postController,
                        maxLines: 5,
                        minLines: 5,
                        decoration: InputDecoration(
                          hintText: "What's on your mind?",
                          hintStyle: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 16.5,
                          ),
                          border: InputBorder.none,
                        ),
                      ),

                      if (taggedFriends.isNotEmpty)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12, top: 4),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: taggedFriends.map((f) {
                                return Chip(
                                  avatar: CircleAvatar(
                                    backgroundColor: primaryBlue.withOpacity(
                                      0.15,
                                    ),
                                    backgroundImage:
                                        (f['profile_image'] ?? '')
                                            .toString()
                                            .isNotEmpty
                                        ? NetworkImage(f['profile_image'] ?? '')
                                        : null,
                                    child:
                                        (f['profile_image'] ?? '')
                                            .toString()
                                            .isNotEmpty
                                        ? const Icon(
                                            Icons.person,
                                            size: 14,
                                            color: primaryBlue,
                                          )
                                        : null,
                                  ),
                                  deleteIcon: const Icon(Icons.close, size: 16),
                                  onDeleted: () {
                                    setState(() => taggedFriends.remove(f));
                                  },
                                  backgroundColor: primaryBlue.withOpacity(0.2),
                                  label: Text(
                                    f['full_name'] ?? '',
                                    style: TextStyle(fontSize: 12.5),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),

                      Obx(() {
                        final controller = postControllerX;
                        if (controller.mediaUrl.isEmpty) {
                          return const SizedBox();
                        }

                        return Padding(
                          padding: const EdgeInsets.only(top: 4, bottom: 12),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Stack(
                              children: [
                                if (controller.mediaType.value == "image")
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxHeight: 280,
                                    ),
                                    child: Image.network(
                                      controller.mediaUrl.value,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),

                                if (controller.mediaType.value == "video")
                                  VideoPreviewPlayer(
                                    videoUrl: controller.mediaUrl.value,
                                  ),

                                Positioned(
                                  top: 10,
                                  right: 10,
                                  child: GestureDetector(
                                    onTap: () {
                                      controller.mediaUrl.value = "";
                                      controller.mediaType.value = "";
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: const BoxDecoration(
                                        color: Colors.black54,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      Divider(color: Colors.grey.shade200, height: 1),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _composerAction(
                            icon: Icons.image_outlined,
                            label: "Gallery",
                            onTap: () => PostController.instance.pickImage(),
                          ),
                          _composerAction(
                            icon: Icons.videocam_outlined,
                            label: "Video",
                            onTap: () => PostController.instance.pickVideo(),
                          ),
                          _composerAction(
                            icon: Icons.local_offer_outlined,
                            label: "Tag",
                            badge: taggedFriends.length,
                            onTap: _openTagFriendsSheet,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: post,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Share Post',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _composerAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    int badge = 0,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(icon, color: primaryBlue, size: 24),
                  if (badge > 0)
                    Positioned(
                      right: -6,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '$badge',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  color: primaryBlue,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- Tag Friends Bottom Sheet ----------------

class _TagFriendsSheet extends StatefulWidget {
  final List<Map<String, dynamic>> currentlyTagged;
  final ValueChanged<List<Map<String, dynamic>>> onDone;

  const _TagFriendsSheet({required this.currentlyTagged, required this.onDone});

  @override
  State<_TagFriendsSheet> createState() => _TagFriendsSheetState();
}

class _TagFriendsSheetState extends State<_TagFriendsSheet> {
  late List<Map<String, dynamic>> selected;
  static const Color primaryBlue = Color(0xFF4A7FE8);

  @override
  void initState() {
    super.initState();
    selected = List.from(widget.currentlyTagged);
  }

  bool _isSelected(String id) => selected.any((f) => f['id'] == id);

  void _toggle(Map<String, dynamic> friend) {
    setState(() {
      if (_isSelected(friend['id'])) {
        selected.removeWhere((f) => f['id'] == friend['id']);
      } else {
        selected.add(friend);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final myId = Get.find<UserController>().user.value!.id;

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Text(
                    "Tag Friends",
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      widget.onDone(selected);
                      Navigator.pop(context);
                    },
                    child: Text(
                      "Done (${selected.length})",
                      style: const TextStyle(
                        color: primaryBlue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('friend_requests')
                    .where('status', isEqualTo: 'accepted')
                    .where(
                      Filter.or(
                        Filter('senderId', isEqualTo: myId),
                        Filter('recieverId', isEqualTo: myId),
                      ),
                    )
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final requests = snapshot.data!.docs;
                  if (requests.isEmpty) {
                    return const Center(child: Text("No friends yet"));
                  }

                  return ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: requests.length,
                    itemBuilder: (context, index) {
                      final data =
                          requests[index].data() as Map<String, dynamic>;
                      final isSender = data['senderId'] == myId;
                      final friendId = isSender
                          ? data['recieverId']
                          : data['senderId'];

                      return FutureBuilder<DocumentSnapshot>(
                        future: FirebaseFirestore.instance
                            .collection('users')
                            .doc(friendId)
                            .get(),
                        builder: (context, snap) {
                          if (!snap.hasData || !snap.data!.exists) {
                            return const SizedBox();
                          }
                          final userData =
                              snap.data!.data() as Map<String, dynamic>;
                          final id = userData['id'] ?? friendId;
                          final selectedNow = _isSelected(id);

                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.grey.shade200,
                              backgroundImage:
                                  (userData['profile_image'] ?? '')
                                      .toString()
                                      .isNotEmpty
                                  ? NetworkImage(userData['profile_image'])
                                  : null,
                              child:
                                  (userData['profile_image'] ?? '')
                                      .toString()
                                      .isEmpty
                                  ? const Icon(Icons.person, color: Colors.grey)
                                  : null,
                            ),
                            title: Text(userData['full_name'] ?? ''),
                            subtitle: Text("@${userData['username'] ?? ''}"),
                            trailing: Icon(
                              selectedNow
                                  ? Icons.check_circle
                                  : Icons.circle_outlined,
                              color: selectedNow
                                  ? primaryBlue
                                  : Colors.grey.shade400,
                            ),
                            onTap: () => _toggle({
                              'id': id,
                              'full_name': userData['full_name'] ?? '',
                              'username': userData['username'] ?? '',
                              'profile_image': userData['profile_image'] ?? '',
                            }),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
