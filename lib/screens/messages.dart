import 'package:classlink/controllers/user_controller.dart';
import 'package:classlink/screens/chat_screen.dart';
import 'package:classlink/widgets/story_avatar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

class Messages extends StatefulWidget {
  const Messages({super.key});

  @override
  State<Messages> createState() => _MessagesState();
}

class _MessagesState extends State<Messages> {
  final UserController userController = Get.find<UserController>();
  String getChatId(String uid1, String uid2) {
    final ids = [uid1, uid2]..sort();
    return ids.join('_');
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final user = userController.user.value;

      if (user == null) {
        return Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            margin: const EdgeInsets.only(bottom: 15),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.white,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 10,
                            width: 120,
                            color: Colors.white,
                          ),
                          const SizedBox(height: 6),
                          Container(height: 10, width: 80, color: Colors.white),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  height: 10,
                  width: double.infinity,
                  color: Colors.white,
                ),
                const SizedBox(height: 6),
                Container(
                  height: 10,
                  width: double.infinity * 0.7,
                  color: Colors.white,
                ),
                const SizedBox(height: 10),
                Container(
                  height: 200,
                  width: double.infinity,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        );
      }
      return Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Image.asset("assets/images/logo1.png", fit: BoxFit.contain),
              const Spacer(),

              StoryAvatar(userId: user.id, imageUrl: user.profileImage),
              // Your action items here
              // CircleAvatar(
              //   radius: 24,
              //   backgroundImage:
              //       (user.profileImage.isNotEmpty &&
              //           user.profileImage.startsWith('http'))
              //       ? NetworkImage(user.profileImage)
              //       : const NetworkImage(
              //           "https://heroesvillains.com/cdn/shop/files/TSAALYDMPU_2.jpg?v=1774549267",
              //         ),
              // ),
            ],
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7.0),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    decoration: InputDecoration(
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(color: Colors.grey.shade400),
                      ),
                      hintText: "Search...",
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                ),
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('friend_requests')
                      .where('status', isEqualTo: 'accepted')
                      .where(
                        Filter.or(
                          Filter('senderId', isEqualTo: user.id),
                          Filter('recieverId', isEqualTo: user.id),
                        ),
                      )
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(child: Text("No chats yet"));
                    }

                    final requests = snapshot.data!.docs;

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: requests.length,
                      itemBuilder: (context, index) {
                        final data =
                            requests[index].data() as Map<String, dynamic>;

                        final isSender = data['senderId'] == user.id;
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

                            return ListTile(
                              leading: StoryAvatar(
                                userId: userData['id'],
                                imageUrl: userData['profile_image'],
                              ),
                              // leading: CircleAvatar(
                              //   backgroundImage: NetworkImage(
                              //     userData['profile_image'] ?? '',
                              //   ),
                              // ),
                              title: Text(userData['full_name'] ?? ''),
                              subtitle: StreamBuilder(stream: FirebaseFirestore.instance.collection('chats').doc(getChatId(user.id, friendId)).snapshots(), builder: (context, chatSnap) {
                                if(!chatSnap.hasData || !chatSnap.data!.exists) {
                                  return const Text("Start chatting");
                                }
                                final chatData = chatSnap.data!.data() as Map<String, dynamic>;
                                final lastMessage = chatData['lastMessage'] as String?;
                                if(lastMessage == null || lastMessage.isEmpty) {
                                  return const Text("Start chatting");
                                }
                                return Text(lastMessage, maxLines: 1, overflow: TextOverflow.ellipsis);
                              },),
                              onTap: () {
                                final chatid = getChatId(user.id, friendId);
                                Get.to(
                                  () => ChatScreen(
                                    chatId: chatid,
                                    friendName: userData['full_name'] ?? '',
                                    friendImage:
                                        userData['profile_image'] ?? '',
                                  ),
                                );
                              },
                            );
                          },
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
    });
  }
}
