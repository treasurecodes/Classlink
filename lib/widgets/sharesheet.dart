import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:classlink/controllers/user_controller.dart';
import 'package:classlink/controllers/story_controller.dart';
import 'package:classlink/data/models/post_model.dart';
import 'package:classlink/widgets/story_avatar.dart';

class ShareSheet extends StatelessWidget {
  final PostModel post;
  const ShareSheet({super.key, required this.post});

  String get postLink => 'https://classlink.app/post/${post.id}';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const Text("Share Post",
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _shareOption(
                  icon: Icons.auto_stories_outlined,
                  label: "Your Story",
                  onTap: () async {
                    Navigator.pop(context);
                    final success =
                        await Get.find<StoryController>().shareToStory(post: post);
                    Get.snackbar(
                      success ? 'Shared' : 'Error',
                      success ? 'Post shared to your story' : 'Could not share',
                    );
                  },
                ),
                _shareOption(
                  icon: Icons.send_outlined,
                  label: "Send to Friend",
                  onTap: () {
                    Navigator.pop(context);
                    Get.bottomSheet(
                      _FriendPickerSheet(post: post),
                      isScrollControlled: true,
                      backgroundColor: Colors.white,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                    );
                  },
                ),
                _shareOption(
                  icon: Icons.link,
                  label: "Copy Link",
                  onTap: () async {
                    await Clipboard.setData(ClipboardData(text: postLink));
                    Navigator.pop(context);
                    Get.snackbar('Copied', 'Link copied to clipboard');
                  },
                ),
                _shareOption(
                  icon: Icons.ios_share_rounded,
                  label: "More",
                  onTap: () {
                    Navigator.pop(context);
                    Share.share('${post.fullName} shared a post on ClassLink\n$postLink');
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _shareOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    const color = Color(0xFF4A7FE8);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}

class _FriendPickerSheet extends StatelessWidget {
  final PostModel post;
  const _FriendPickerSheet({required this.post});

  String _getChatId(String uid1, String uid2) {
    final ids = [uid1, uid2]..sort();
    return ids.join('_');
  }

  Future<void> _sendPostToFriend(String friendId) async {
    final myId = Get.find<UserController>().user.value!.id;
    final chatId = _getChatId(myId, friendId);

    await FirebaseFirestore.instance
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .add({
      'senderId': myId,
      'type': 'post',
      'postId': post.id,
      'postImage': post.imageUrl,
      'postCaption': post.content,
      'postOwnerName': post.fullName,
      'timestamp': FieldValue.serverTimestamp(),
    });

    await FirebaseFirestore.instance.collection('chats').doc(chatId).set({
      'participants': chatId.split('_'),
      'lastMessage': '📷 Shared a post',
      'lastMessageTime': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    final myId = Get.find<UserController>().user.value!.id;

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.6,
      child: Column(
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
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text("Send to",
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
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
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final data = requests[index].data() as Map<String, dynamic>;
                    final isSender = data['senderId'] == myId;
                    final friendId = isSender ? data['recieverId'] : data['senderId'];

                    return FutureBuilder<DocumentSnapshot>(
                      future: FirebaseFirestore.instance
                          .collection('users')
                          .doc(friendId)
                          .get(),
                      builder: (context, snap) {
                        if (!snap.hasData || !snap.data!.exists) {
                          return const SizedBox();
                        }
                        final userData = snap.data!.data() as Map<String, dynamic>;

                        return ListTile(
                          leading: StoryAvatar(
                            userId: userData['id'],
                            imageUrl: userData['profile_image'],
                          ),
                          title: Text(userData['full_name'] ?? ''),
                          trailing: ElevatedButton(
                            onPressed: () async {
                              await _sendPostToFriend(friendId);
                              Navigator.pop(context);
                              Get.snackbar('Sent', 'Post sent to ${userData['full_name']}');
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4A7FE8),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20)),
                            ),
                            child: const Text("Send",
                                style: TextStyle(color: Colors.white)),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}