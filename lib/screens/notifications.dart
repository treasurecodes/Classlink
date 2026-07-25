import 'package:classlink/controllers/user_controller.dart';
import 'package:classlink/data/models/post_model.dart';
import 'package:classlink/widgets/notification_tile.dart';
import 'package:classlink/widgets/post_view.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Notifications extends StatefulWidget {
  Notifications({super.key});

  @override
  State<Notifications> createState() => _NotificationsState();
}

class _NotificationsState extends State<Notifications> {
  static const Color primaryBlue = Color(0xFF0044FF);

  String _timeAgo(Timestamp? ts) {
    if (ts == null) return '';
    final diff = DateTime.now().difference(ts.toDate());
    if (diff.inMinutes < 1) return 'now';
    if (diff.inHours < 1) return '${diff.inMinutes}m';
    if (diff.inDays < 1) return '${diff.inHours}h';
    return '${diff.inDays}d';
  }

  Future<void> _openTaggedPost(
    String postId,
    String notifId,
    String myId,
  ) async {
    // mark as read
    await FirebaseFirestore.instance
        .collection('users')
        .doc(myId)
        .collection('notifications')
        .doc(notifId)
        .update({'is_read': true});

    final doc = await FirebaseFirestore.instance
        .collection('posts')
        .doc(postId)
        .get();
    if (!doc.exists) {
      Get.snackbar('Unavailable', 'This post no longer exists');
      return;
    }

    final post = PostModel.fromMap(doc.data() as Map<String, dynamic>);
    Get.to(() => PostView(post: post));
  }

  @override
  Widget build(BuildContext context) {
    final myId = Get.find<UserController>().user.value!.id;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => null,
          icon: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade500, width: 1),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(Icons.arrow_back_ios_outlined),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Icon(Icons.settings),
          ),
        ],
        title: Text("Notifications"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ---------- Friend Requests ----------
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('friend_requests')
                .where('recieverId', isEqualTo: myId)
                .where('status', isEqualTo: 'pending')
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const SizedBox();
              }
              final requests = snapshot.data!.docs;
              if (requests.isEmpty) return const SizedBox();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Friend Requests",
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  ...requests.map((requestDoc) {
                    final request = requestDoc.data() as Map<String, dynamic>;

                    return FutureBuilder<DocumentSnapshot>(
                      future: FirebaseFirestore.instance
                          .collection('users')
                          .doc(request['senderId'])
                          .get(),
                      builder: (context, userSnapshot) {
                        if (!userSnapshot.hasData) return const SizedBox();

                        final sender =
                            userSnapshot.data!.data() as Map<String, dynamic>;

                        return NotificationTile(
                          sender: sender,
                          requestId: requestDoc.id,
                          senderId: request['senderId'],
                          receiverId: request['recieverId'],
                        );
                      },
                    );
                  }),
                  const SizedBox(height: 24),
                ],
              );
            },
          ),

          // ---------- Activity (tags, likes, comments, etc) ----------
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(myId)
                .collection('notifications')
                .orderBy('created_at', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final docs = snapshot.data!.docs;
              if (docs.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: Center(child: Text('No notifications')),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Activity",
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  ...docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final isRead = data['is_read'] == true;
                    final fromName = data['from_user_name'] ?? '';
                    final fromImage = data['from_user_image'] ?? '';
                    final postId = data['post_id'] ?? '';
                    final type = data['type'] ?? '';

                    String message;
                    switch (type) {
                      case 'tag':
                        message = 'tagged you in a post';
                        break;
                      case 'like':
                        message = 'liked your post';
                        break;
                      case 'comment':
                        final preview = data['preview_text'] ?? '';
                        message = preview.toString().isNotEmpty
                            ? 'commented: "$preview"'
                            : 'commented on your post';
                        break;
                      default:
                        message = 'sent you a notification';
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: isRead
                            ? Colors.white
                            : primaryBlue.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        leading: CircleAvatar(
                          backgroundColor: Colors.grey.shade200,
                          backgroundImage: fromImage.toString().isNotEmpty
                              ? NetworkImage(fromImage)
                              : null,
                          child: fromImage.toString().isEmpty
                              ? const Icon(Icons.person, color: Colors.grey)
                              : null,
                        ),
                        title: RichText(
                          text: TextSpan(
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 14,
                            ),
                            children: [
                              TextSpan(
                                text: fromName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              TextSpan(text: " $message"),
                            ],
                          ),
                        ),
                        subtitle: Text(
                          _timeAgo(data['created_at'] as Timestamp?),
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 12,
                          ),
                        ),
                        trailing: !isRead
                            ? Container(
                                width: 9,
                                height: 9,
                                decoration: const BoxDecoration(
                                  color: primaryBlue,
                                  shape: BoxShape.circle,
                                ),
                              )
                            : null,
                        onTap: () {
                          if (postId.toString().isNotEmpty) {
                            _openTaggedPost(postId, doc.id, myId);
                          }
                        },
                      ),
                    );
                  }),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
