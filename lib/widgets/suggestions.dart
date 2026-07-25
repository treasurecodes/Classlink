import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:classlink/controllers/user_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Suggestions extends StatefulWidget {
  const Suggestions({Key? key}) : super(key: key);

  @override
  State<Suggestions> createState() => _SuggestionsState();
}

class _SuggestionsState extends State<Suggestions> {
  static const Color primaryBlue = Color(0xFF0044FF);

  // Tracks button state per user while a request is being sent
  final Set<String> _sendingTo = {};
  final Set<String> _sentTo = {};

  @override
  Widget build(BuildContext context) {
    final myId = Get.find<UserController>().user.value?.id;
    if (myId == null) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Suggestions", style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 10),
        SizedBox(
          height: 190,
          child: StreamBuilder<QuerySnapshot>(
            // Get existing friend_requests involving me (any status)
            stream: FirebaseFirestore.instance
                .collection('friend_requests')
                .where(
                  Filter.or(
                    Filter('senderId', isEqualTo: myId),
                    Filter('recieverId', isEqualTo: myId),
                  ),
                )
                .snapshots(),
            builder: (context, requestSnapshot) {
              if (!requestSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              // Build a set of user IDs to exclude (already friends/pending/etc)
              final excludedIds = <String>{myId};
              for (final doc in requestSnapshot.data!.docs) {
                final data = doc.data() as Map<String, dynamic>;
                final sender = data['senderId'] as String?;
                final receiver = data['recieverId'] as String?;
                if (sender != null) excludedIds.add(sender);
                if (receiver != null) excludedIds.add(receiver);
              }

              return FutureBuilder<QuerySnapshot>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .limit(30) // pull a batch, filter client-side
                    .get(),
                builder: (context, userSnapshot) {
                  if (!userSnapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final suggestions = userSnapshot.data!.docs
                      .where((doc) => !excludedIds.contains(doc.id))
                      .toList();

                  if (suggestions.isEmpty) {
                    return const Center(
                      child: Text(
                        "No suggestions right now",
                        style: TextStyle(color: Colors.grey),
                      ),
                    );
                  }

                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: suggestions.length,
                    itemBuilder: (context, index) {
                      final data =
                          suggestions[index].data() as Map<String, dynamic>;
                      final userId = suggestions[index].id;
                      final fullName = data['full_name'] ?? '';
                      final profileImage = data['profile_image'] ?? '';
                      final isSending = _sendingTo.contains(userId);
                      final isSent = _sentTo.contains(userId);

                      return Container(
                        width: 130,
                        margin: const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 36,
                              backgroundColor: Colors.grey.shade200,
                              backgroundImage:
                                  (profileImage as String).isNotEmpty
                                      ? NetworkImage(profileImage)
                                      : null,
                              child: profileImage.isEmpty
                                  ? const Icon(Icons.person,
                                      color: Colors.grey, size: 30)
                                  : null,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              fullName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              height: 32,
                              child: ElevatedButton(
                                onPressed: (isSending || isSent)
                                    ? null
                                    : () => _sendFriendRequest(
                                          myId: myId,
                                          friendId: userId,
                                        ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      isSent ? Colors.grey.shade300 : primaryBlue,
                                  padding: EdgeInsets.zero,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                                child: isSending
                                    ? const SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        isSent ? "Sent" : "Add",
                                        style: TextStyle(
                                          color: isSent
                                              ? Colors.grey.shade700
                                              : Colors.white,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                            ),
                          ],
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
    );
  }

  Future<void> _sendFriendRequest({
    required String myId,
    required String friendId,
  }) async {
    setState(() => _sendingTo.add(friendId));

    try {
      await FirebaseFirestore.instance.collection('friend_requests').add({
        'senderId': myId,
        'recieverId': friendId,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        setState(() {
          _sendingTo.remove(friendId);
          _sentTo.add(friendId);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _sendingTo.remove(friendId));
      }
      Get.snackbar('Error', 'Could not send friend request');
    }
  }
}