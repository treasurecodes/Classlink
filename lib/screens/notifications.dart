import 'package:classlink/controllers/user_controller.dart';
import 'package:classlink/data/models/notification_model.dart';
import 'package:classlink/data/models/user_model.dart';
import 'package:classlink/widgets/notification_tile.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Notifications extends StatefulWidget {
  Notifications({super.key});

  @override
  State<Notifications> createState() => _NotificationsState();
}

class _NotificationsState extends State<Notifications> {
  final List<NotificationModel> newNotifications = [
    NotificationModel(
      image: 'https://picsum.photos/200',
      username: 'Jasper Edward',
      message: 'Started following you',
      time: '34m',
      showFollowButton: true,
    ),
    NotificationModel(
      image: 'https://picsum.photos/201',
      username: 'Patrick Nick',
      message: 'Started following you',
      time: '2h',
      showFollowButton: true,
      isFollowing: true,
    ),
    NotificationModel(
      image: 'https://picsum.photos/202',
      username: 'Patrick Nick',
      message: 'liked your video',
      time: '2h',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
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
        actions: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Icon(Icons.settings),
          ),
        ],
        title: Text("Notifications"),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('friend_requests')
            .where(
              'recieverId',
              isEqualTo: Get.find<UserController>().user.value!.id,
            )
            .where('status', isEqualTo: 'pending')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final requests = snapshot.data!.docs;

          if (requests.isEmpty) {
            return const Center(child: Text('No notifications'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final requestDoc = requests[index];
              final request = requestDoc.data() as Map<String, dynamic>;

              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .doc(request['senderId'])
                    .get(),
                builder: (context, userSnapshot) {
                  if (!userSnapshot.hasData) {
                    return const SizedBox();
                  }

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
            },
          );
        },
      ),
    );
  }
}

              // const SizedBox(height: 16),
              // ...newNotifications.map(
              //   (e) => NotificationTile(notification: e),
              // ),

              // const SizedBox(height: 30),

              // const Text(
              //   'Yesterday',
              //   style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              // ),
              // ...newNotifications.map((e) => NotificationTile(notification: e)),
      
