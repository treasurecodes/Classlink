import 'package:classlink/controllers/user_controller.dart';
import 'package:classlink/data/models/post_model.dart';
import 'package:classlink/widgets/post_view.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ChatScreen extends StatefulWidget {
  final String chatId;
  final String friendName;
  final String friendImage;
  const ChatScreen({
    super.key,
    required this.chatId,
    required this.friendName,
    required this.friendImage,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class AppColors {
  static const Color primaryBlue = 
   Color(0xFF0038CC)
  ; // app bar / send button — muted indigo-blue, not harsh
  static const Color lightBlue = Color(
    0xFFE8F0FE,
  ); // sent message bubble — soft, airy
  static const Color chatBackground = Color(
    0xFFF4F7FC,
  ); // screen wallpaper — barely-there blue tint
  static const Color accentBlue = Color(
    0xFF6C9BF5,
  ); // links, highlights, unread badges
}

class _ChatScreenState extends State<ChatScreen> {
  final UserController userController = Get.find<UserController>();
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  CollectionReference get _messages => FirebaseFirestore.instance
      .collection('chats')
      .doc(widget.chatId)
      .collection('messages');

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final myId = userController.user.value!.id;

    _controller.clear();

    await _messages.add({
      'senderId': myId,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
    });

    await FirebaseFirestore.instance
        .collection('chats')
        .doc(widget.chatId)
        .set({
          'participants': widget.chatId.split('_'),
          'lastMessage': text,
          'lastMessageTime': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  String _formatTime(Timestamp? ts) {
    if (ts == null) return '';
    return DateFormat('h:mm a').format(ts.toDate());
  }

  @override
  Widget build(BuildContext context) {
    final myId = userController.user.value!.id;

    return Scaffold(
      backgroundColor: AppColors
          .chatBackground, // light blue-tinted wallpaper instead of beige
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        elevation: 1,
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 23,
              backgroundColor: AppColors.primaryBlue,
              backgroundImage:
                  (widget.friendImage.isNotEmpty &&
                      widget.friendImage.startsWith('http'))
                  ? NetworkImage(widget.friendImage)
                  : null,
              child:
                  (widget.friendImage.isEmpty ||
                      !widget.friendImage.startsWith('http'))
                  ? const Icon(Icons.person, color: Colors.grey)
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.friendName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: const [
          Icon(Icons.videocam_outlined),
          SizedBox(width: 16),
          Icon(Icons.call_outlined),
          SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _messages
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!.docs;

                if (docs.isEmpty) {
                  return const Center(
                    child: Text(
                      "Say hi 👋",
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 12,
                  ),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final isMe = data['senderId'] == myId;
                    final time = _formatTime(data['timestamp'] as Timestamp?);
                    if (data['type'] == 'post') {
                      final postId = data['postId'] as String?;
                      return Align(
                        alignment: isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: GestureDetector(
                          onTap: () async {
                            if (postId == null) return;
                            showDialog(
                              context: context,
                              builder: (_) => const Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                            try {
                              final doc = await FirebaseFirestore.instance
                                  .collection('posts')
                                  .doc(postId)
                                  .get();
                              Navigator.pop(context);
                              if (!doc.exists) {
                                Get.snackbar(
                                  'Unavailable',
                                  'This post no longer exists',
                                );
                                return;
                              }

                              final post = PostModel.fromMap(
                                doc.data() as Map<String, dynamic>,
                              );
                              Get.to(() => PostView(post: post));
                            } catch (e) {
                              Navigator.pop(context);
                              Get.snackbar('Error', 'Could not load post');
                            }
                          },
                          child: Container(
                            width: 220,
                            margin: const EdgeInsets.symmetric(
                              vertical: 4,
                              horizontal: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if ((data['postImage'] as String?)
                                        ?.isNotEmpty ==
                                    true)
                                  Image.network(
                                    data['postImage'],
                                    height: 160,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Text(
                                    "${data['postOwnerName']}: ${data['postCaption'] ?? ''}",
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                    return Align(
                      alignment: isMe
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.75,
                        ),
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 3),
                          padding: const EdgeInsets.only(
                            left: 12,
                            right: 10,
                            top: 8,
                            bottom: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isMe ? AppColors.lightBlue : Colors.white,

                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(12),
                              topRight: const Radius.circular(12),
                              bottomLeft: Radius.circular(isMe ? 12 : 0),
                              bottomRight: Radius.circular(isMe ? 0 : 12),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 1,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                data['text'] ?? '',
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    time,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  if (isMe) ...[
                                    const SizedBox(width: 3),
                                    Icon(
                                      Icons.done_all,
                                      size: 14,
                                      color: Colors.blue.shade700,
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.emoji_emotions_outlined,
                        color: Colors.grey,
                      ),
                      onPressed: () {},
                    ),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        minLines: 1,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          hintText: "Message",
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.attach_file, color: Colors.grey),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            CircleAvatar(
              radius: 24,
              backgroundColor: Color(0xFF0044FF), // was Color(0xFF075E54)
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white, size: 20),
                onPressed: _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
