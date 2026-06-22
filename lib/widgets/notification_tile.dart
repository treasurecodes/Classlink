import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.sender,
    required this.requestId,
    required this.senderId,
    required this.receiverId,
  });

  final Map<String, dynamic> sender;
  final String requestId;
  final String senderId;
  final String receiverId;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          /// PROFILE IMAGE
          CircleAvatar(
            radius: 26,
            backgroundImage: NetworkImage(
              sender['profile_image'] ?? 'https://via.placeholder.com/150',
            ),
          ),

          const SizedBox(width: 12),

          /// TEXT SECTION
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                      height: 1.3,
                    ),
                    children: [
                      TextSpan(
                        text: sender['full_name'] ?? '',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const TextSpan(text: " sent you a friend request"),
                    ],
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  "Just now",
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          /// ACTION BUTTONS
          Column(
            children: [
              /// ACCEPT
              ElevatedButton(
                onPressed: () async {
                  final firestore = FirebaseFirestore.instance;

                  await firestore
                      .collection('friend_requests')
                      .doc(requestId)
                      .update({'status': 'accepted'});

                  await firestore
                      .collection('users')
                      .doc(receiverId)
                      .collection('friends')
                      .doc(senderId)
                      .set({'createdAt': FieldValue.serverTimestamp()});

                  await firestore
                      .collection('users')
                      .doc(senderId)
                      .collection('friends')
                      .doc(receiverId)
                      .set({'createdAt': FieldValue.serverTimestamp()});
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0044FF),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  "Accept",
                  style: TextStyle(fontSize: 12, color: Colors.white),
                ),
              ),

              const SizedBox(height: 6),

              /// DECLINE
              ElevatedButton(
                onPressed: () async {
                  await FirebaseFirestore.instance
                      .collection('friend_requests')
                      .doc(requestId)
                      .delete();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  "Decline",
                  style: TextStyle(fontSize: 12, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
