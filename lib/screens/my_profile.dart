import 'package:classlink/controllers/feed_controller.dart';
import 'package:classlink/controllers/user_controller.dart';
import 'package:classlink/data/models/post_model.dart';
import 'package:classlink/screens/edit_profile.dart';
import 'package:classlink/widgets/mediagrid_widget.dart';
import 'package:classlink/widgets/post_card.dart';
import 'package:classlink/widgets/post_view.dart';
import 'package:classlink/widgets/story_avatar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

class MyProfile extends StatefulWidget {
  const MyProfile({super.key});

  @override
  State<MyProfile> createState() => _MyProfileState();
}

class _MyProfileState extends State<MyProfile> {
  final UserController userController = Get.find<UserController>();
  final FeedController feedController = Get.find<FeedController>();

  @override
  void initState() {
    super.initState();

    final user = userController.user.value;
    if (user != null) {
      feedController.startListening(user);
    }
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
      return DefaultTabController(
        length: 2,
        child: Scaffold(
          body: CustomScrollView(
            slivers: [
              /// ================= APP BAR =================
              SliverAppBar(
                pinned: true,
                title: Text("${user.username}'s Profile"),
                leading: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade500),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(Icons.arrow_back_ios_outlined),
                  ),
                ),
              ),

              /// ================= PROFILE HEADER =================
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          StoryAvatar(
                            userId: user.id,
                            radius: 40,
                            imageUrl: user.profileImage,
                          ),
                          // CircleAvatar(
                          //   radius: 40,
                          //   backgroundImage: (user.profileImage.isNotEmpty &&
                          //           user.profileImage.startsWith('http'))
                          //       ? NetworkImage(user.profileImage)
                          //       : const NetworkImage(
                          //           "https://heroesvillains.com/cdn/shop/files/TSAALYDMPU_2.jpg",
                          //         ),
                          // ),
                          const SizedBox(width: 15),

                          _statBox(
                            "Posts",
                            feedController.posts
                                .where((post) => post.userId == user.id)
                                .length
                                .toString(),
                          ),
                          const SizedBox(width: 15),
                          _statBox("Followers", user.followersCount.toString()),
                          const SizedBox(width: 15),
                          _statBox("Following", user.followingCount.toString()),
                        ],
                      ),

                      const SizedBox(height: 15),

                      Text(
                        user.fullName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        '@${user.username}',
                        style: const TextStyle(
                          color: Color(0xFF0044FF),
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(user.bio.isNotEmpty ? user.bio : "No bio available"),

                      const SizedBox(height: 10),

                      _infoRow(Icons.email, user.email),
                      _infoRow(Icons.school, user.universityName),
                      _infoRow(Icons.leaderboard, user.level),
                      _infoRow(Icons.account_balance, user.departmentName),

                      const SizedBox(height: 15),

                      ElevatedButton(
                        onPressed: () => Get.to(() => EditProfile()),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0044FF),
                        ),
                        child: const Text(
                          'Edit Profile',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              /// ================= STICKY TAB BAR =================
              /// ================= STICKY TAB BAR =================
              SliverPersistentHeader(
                pinned: true,
                delegate: _SliverTabBarDelegate(
                  const TabBar(
                    labelColor: Colors.black,
                    unselectedLabelColor: Colors.grey,
                    indicatorColor: Color(0xFF0044FF),
                    tabs: [
                      Tab(text: 'Posts'),
                      Tab(text: 'Media'),
                    ],
                  ),
                ),
              ),

              /// ================= TAB CONTENT =================
              SliverToBoxAdapter(
                child: SizedBox(
                  height: MediaQuery.of(context).size.height,
                  child: TabBarView(
                    children: [
                      /// POSTS
                      Obx(() {
                        final posts = feedController.posts
                            .where((post) => post.userId == user.id)
                            .toList();

                        if (posts.isEmpty) {
                          return const Center(child: Text("No posts yet"));
                        }

                        return ListView.builder(
                          padding: EdgeInsets.zero,
                          physics: const ClampingScrollPhysics(),
                          itemCount: posts.length,
                          itemBuilder: (context, index) {
                            return PostCard(post: posts[index], user: user);
                          },
                        );
                      }),

                      /// MEDIA
                      MediaGridWidget(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _statBox(String label, String count) {
    return Container(
      child: Column(
        children: [
          Text(count, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: Colors.black)),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    if (text.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade600),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(color: Colors.grey.shade800)),
        ],
      ),
    );
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _SliverTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: Colors.white, child: tabBar);
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return false;
  }
}
