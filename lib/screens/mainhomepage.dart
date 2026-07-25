import 'package:classlink/controllers/feed_controller.dart';
import 'package:classlink/controllers/user_controller.dart';
import 'package:classlink/data/models/post_model.dart';
import 'package:classlink/screens/story.dart';
import 'package:classlink/widgets/post_card.dart';
import 'package:classlink/widgets/profile_scroller.dart';
import 'package:classlink/widgets/story_avatar.dart';
import 'package:classlink/widgets/suggestions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

class MainHomePage extends StatefulWidget {
  const MainHomePage({super.key});

  @override
  State<MainHomePage> createState() => _MainHomePageState();
}

class _MainHomePageState extends State<MainHomePage> {
  final UserController userController = Get.find<UserController>();
  final FeedController feedController = Get.find<FeedController>();

  @override
  void initState() {
    super.initState();

    ever(userController.user, (user) {
      if (user != null) {
        feedController.startListening(user);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final user = userController.user.value;

      if (user == null) {
        return Center(child: const CircularProgressIndicator());
      }
      return Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Image.asset("assets/images/logo1.png", fit: BoxFit.contain),
              const Spacer(),
              // Your action items here
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: IconButton(onPressed: () {}, icon: Icon(Icons.search)),
              ),
              const SizedBox(width: 8),
              StoryAvatar(
                userId: user.id,
                imageUrl: user.profileImage,
                radius: 24,
                onTap: () {
                  Get.to(() => Story(userId: user.id));
                },
              ),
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
          automaticallyImplyLeading: false, // Remove default leading space
        ),
        body: Obx(() {
          final user = userController.user.value;

          if (user == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final posts = feedController.posts;

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
            children: [
              // OPTIONAL: your header widgets
              ProfileScroller(),
              const SizedBox(height: 10),

              if (posts.isEmpty)
                const Center(child: Text("No posts yet"))
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    return PostCard(post: posts[index], user: user);
                  },
                ),

              const SizedBox(height: 14),
              Suggestions(),
            ],
          );
        }),

        // body: SingleChildScrollView(
        //   child: Padding(
        //     padding: const EdgeInsets.only(left: 21.0, right: 21),
        //     child: Column(
        //       children: [
        //         const SizedBox(height: 20),
        //         ProfileScroller(),
        //         const SizedBox(height: 15),
        //         Container(
        //           padding: EdgeInsets.all(10),
        //           decoration: BoxDecoration(
        //             border: Border.all(color: Colors.grey.shade300),
        //             borderRadius: BorderRadius.circular(15),
        //           ),
        //           child: Column(
        //             crossAxisAlignment: CrossAxisAlignment.start,
        //             children: [
        //               Row(
        //                 children: [
        //                   CircleAvatar(
        //                     radius: 30,
        //                     backgroundImage: NetworkImage(
        //                       "https://fwmedia.fandomwire.com/wp-content/uploads/2025/03/21030458/minato-namikaze-1.jpg",
        //                     ),
        //                   ),
        //                   const SizedBox(width: 10),
        //                   Expanded(
        //                     child: Column(
        //                       crossAxisAlignment: CrossAxisAlignment.start,
        //                       children: [
        //                         Text(
        //                           "Minato Namikaze",
        //                           style: Theme.of(context).textTheme.titleMedium
        //                               ?.copyWith(fontWeight: FontWeight.bold),
        //                         ),
        //                         const SizedBox(height: 4),
        //                         Text(
        //                           "3m ago",
        //                           style: Theme.of(context).textTheme.bodySmall
        //                               ?.copyWith(color: Colors.grey),
        //                         ),
        //                       ],
        //                     ),
        //                   ),

        //                   // Follow button
        //                   Text(
        //                     "Follow",
        //                     style: TextStyle(
        //                       color: Color(0xFF0044FF),
        //                       fontWeight: FontWeight.bold,
        //                       fontSize: 14,
        //                     ),
        //                   ),

        //                   const SizedBox(width: 8),

        //                   IconButton(
        //                     onPressed: () {},
        //                     icon: Icon(Icons.more_vert),
        //                     padding: EdgeInsets.zero,
        //                     constraints: BoxConstraints(),
        //                   ),
        //                 ],
        //               ),
        //               const SizedBox(height: 10),
        //               Text(
        //                 "How to be a good student",
        //                 style: Theme.of(context).textTheme.bodySmall,
        //               ),
        //               const SizedBox(height: 10),
        //               Text(
        //                 "A good student stays disciplined, curious, and committed to learning. They manage their time well and ask questions when needed. Respect and consistency help them succeed.",
        //               ),
        //               const SizedBox(height: 10),
        //               Row(
        //                 children: [
        //                   Container(
        //                     padding: EdgeInsets.all(6),
        //                     decoration: BoxDecoration(
        //                       color: Color.fromARGB(123, 0, 68, 255),
        //                       borderRadius: BorderRadius.circular(10),
        //                     ),
        //                     child: Row(
        //                       children: [
        //                         Icon(
        //                           Icons.favorite,
        //                           color: Color.fromARGB(246, 0, 68, 255),
        //                         ),
        //                         Text(
        //                           "832",
        //                           style: TextStyle(
        //                             color: Color.fromARGB(246, 0, 68, 255),
        //                           ),
        //                         ),
        //                       ],
        //                     ),
        //                   ),
        //                   const SizedBox(width: 10),
        //                   Container(
        //                     padding: EdgeInsets.all(6),
        //                     decoration: BoxDecoration(
        //                       border: Border.all(color: Colors.grey.shade300),
        //                       borderRadius: BorderRadius.circular(10),
        //                     ),
        //                     child: Row(
        //                       children: [Icon(Icons.comment), Text("30")],
        //                     ),
        //                   ),
        //                   const SizedBox(width: 10),

        //                   Container(
        //                     padding: EdgeInsets.all(6),
        //                     decoration: BoxDecoration(
        //                       border: Border.all(color: Colors.grey.shade300),
        //                       borderRadius: BorderRadius.circular(10),
        //                     ),
        //                     child: Row(
        //                       children: [Icon(Icons.share), Text("12")],
        //                     ),
        //                   ),

        //                   const Spacer(),

        //                   Container(
        //                     padding: EdgeInsets.all(6),
        //                     decoration: BoxDecoration(
        //                       border: Border.all(color: Colors.grey.shade300),
        //                       borderRadius: BorderRadius.circular(10),
        //                     ),
        //                     child: Center(child: Icon(Icons.bookmark_border)),
        //                   ),
        //                 ],
        //               ),
        //             ],
        //           ),
        //         ),
        //         const SizedBox(height: 20),
        //         Container(
        //           padding: EdgeInsets.all(10),
        //           decoration: BoxDecoration(
        //             border: Border.all(color: Colors.grey.shade300),
        //             borderRadius: BorderRadius.circular(15),
        //           ),
        //           child: Column(
        //             crossAxisAlignment: CrossAxisAlignment.start,
        //             children: [
        //               Row(
        //                 children: [
        //                   CircleAvatar(
        //                     radius: 30,
        //                     backgroundImage: NetworkImage(
        //                       "https://fwmedia.fandomwire.com/wp-content/uploads/2025/03/21030458/minato-namikaze-1.jpg",
        //                     ),
        //                   ),
        //                   const SizedBox(width: 10),
        //                   Expanded(
        //                     child: Column(
        //                       crossAxisAlignment: CrossAxisAlignment.start,
        //                       children: [
        //                         Text(
        //                           "Minato Namikaze",
        //                           style: Theme.of(context).textTheme.titleMedium
        //                               ?.copyWith(fontWeight: FontWeight.bold),
        //                         ),
        //                         const SizedBox(height: 4),
        //                         Text(
        //                           "3m ago",
        //                           style: Theme.of(context).textTheme.bodySmall
        //                               ?.copyWith(color: Colors.grey),
        //                         ),
        //                       ],
        //                     ),
        //                   ),

        //                   // Follow button
        //                   Text(
        //                     "Follow",
        //                     style: TextStyle(
        //                       color: Color(0xFF0044FF),
        //                       fontWeight: FontWeight.bold,
        //                       fontSize: 14,
        //                     ),
        //                   ),

        //                   const SizedBox(width: 8),

        //                   IconButton(
        //                     onPressed: () {},
        //                     icon: Icon(Icons.more_vert),
        //                     padding: EdgeInsets.zero,
        //                     constraints: BoxConstraints(),
        //                   ),
        //                 ],
        //               ),
        //               const SizedBox(height: 10),
        //               Text(
        //                 "How to be a good student",
        //                 style: Theme.of(context).textTheme.bodySmall,
        //               ),
        //               const SizedBox(height: 10),
        //               Text(
        //                 "A good student stays disciplined, curious, and committed to learning. They manage their time well and ask questions when needed. Respect and consistency help them succeed.",
        //               ),
        //               const SizedBox(height: 10),
        //               Container(
        //                 height: 220,
        //                 decoration: BoxDecoration(
        //                   borderRadius: BorderRadius.circular(20),
        //                   image: DecorationImage(
        //                     fit: BoxFit.cover,
        //                     image: NetworkImage(
        //                       "https://fwmedia.fandomwire.com/wp-content/uploads/2025/03/21030458/minato-namikaze-1.jpg",
        //                     ),
        //                   ),
        //                 ),
        //               ),
        //               const SizedBox(height: 10),
        //               Row(
        //                 children: [
        //                   Container(
        //                     padding: EdgeInsets.all(6),
        //                     decoration: BoxDecoration(
        //                       color: Color.fromARGB(123, 0, 68, 255),
        //                       borderRadius: BorderRadius.circular(10),
        //                     ),
        //                     child: Row(
        //                       children: [
        //                         Icon(
        //                           Icons.favorite,
        //                           color: Color.fromARGB(246, 0, 68, 255),
        //                         ),
        //                         Text(
        //                           "832",
        //                           style: TextStyle(
        //                             color: Color.fromARGB(246, 0, 68, 255),
        //                           ),
        //                         ),
        //                       ],
        //                     ),
        //                   ),
        //                   const SizedBox(width: 10),
        //                   Container(
        //                     padding: EdgeInsets.all(6),
        //                     decoration: BoxDecoration(
        //                       border: Border.all(color: Colors.grey.shade300),
        //                       borderRadius: BorderRadius.circular(10),
        //                     ),
        //                     child: Row(
        //                       children: [Icon(Icons.comment), Text("30")],
        //                     ),
        //                   ),
        //                   const SizedBox(width: 10),

        //                   Container(
        //                     padding: EdgeInsets.all(6),
        //                     decoration: BoxDecoration(
        //                       border: Border.all(color: Colors.grey.shade300),
        //                       borderRadius: BorderRadius.circular(10),
        //                     ),
        //                     child: Row(
        //                       children: [Icon(Icons.share), Text("12")],
        //                     ),
        //                   ),

        //                   const Spacer(),

        //                   Container(
        //                     padding: EdgeInsets.all(6),
        //                     decoration: BoxDecoration(
        //                       border: Border.all(color: Colors.grey.shade300),
        //                       borderRadius: BorderRadius.circular(10),
        //                     ),
        //                     child: Center(child: Icon(Icons.bookmark_border)),
        //                   ),
        //                 ],
        //               ),
        //             ],
        //           ),
        //         ),
        //         const SizedBox(height: 20),
        //         Container(
        //           padding: EdgeInsets.all(10),
        //           decoration: BoxDecoration(
        //             border: Border.all(color: Colors.grey.shade300),
        //             borderRadius: BorderRadius.circular(15),
        //           ),
        //           child: Column(
        //             crossAxisAlignment: CrossAxisAlignment.start,
        //             children: [
        //               Row(
        //                 children: [
        //                   CircleAvatar(
        //                     radius: 30,
        //                     backgroundImage: NetworkImage(
        //                       "https://fwmedia.fandomwire.com/wp-content/uploads/2025/03/21030458/minato-namikaze-1.jpg",
        //                     ),
        //                   ),
        //                   const SizedBox(width: 10),
        //                   Expanded(
        //                     child: Column(
        //                       crossAxisAlignment: CrossAxisAlignment.start,
        //                       children: [
        //                         Text(
        //                           "Minato Namikaze",
        //                           style: Theme.of(context).textTheme.titleMedium
        //                               ?.copyWith(fontWeight: FontWeight.bold),
        //                         ),
        //                         const SizedBox(height: 4),
        //                         Text(
        //                           "3m ago",
        //                           style: Theme.of(context).textTheme.bodySmall
        //                               ?.copyWith(color: Colors.grey),
        //                         ),
        //                       ],
        //                     ),
        //                   ),

        //                   // Follow button
        //                   Text(
        //                     "Follow",
        //                     style: TextStyle(
        //                       color: Color(0xFF0044FF),
        //                       fontWeight: FontWeight.bold,
        //                       fontSize: 14,
        //                     ),
        //                   ),

        //                   const SizedBox(width: 8),

        //                   IconButton(
        //                     onPressed: () {},
        //                     icon: Icon(Icons.more_vert),
        //                     padding: EdgeInsets.zero,
        //                     constraints: BoxConstraints(),
        //                   ),
        //                 ],
        //               ),
        //               const SizedBox(height: 10),
        //               Text(
        //                 "How to be a good student",
        //                 style: Theme.of(context).textTheme.bodySmall,
        //               ),
        //               const SizedBox(height: 10),
        //               Text(
        //                 "A good student stays disciplined, curious, and committed to learning. They manage their time well and ask questions when needed. Respect and consistency help them succeed.",
        //               ),
        //               const SizedBox(height: 10),
        //               Container(
        //                 height: 220,
        //                 decoration: BoxDecoration(
        //                   borderRadius: BorderRadius.circular(20),
        //                   image: DecorationImage(
        //                     fit: BoxFit.cover,
        //                     image: NetworkImage(
        //                       "https://fwmedia.fandomwire.com/wp-content/uploads/2025/03/21030458/minato-namikaze-1.jpg",
        //                     ),
        //                   ),
        //                 ),
        //               ),
        //               const SizedBox(height: 10),
        //               Row(
        //                 children: [
        //                   Container(
        //                     padding: EdgeInsets.all(6),
        //                     decoration: BoxDecoration(
        //                       color: Color.fromARGB(123, 0, 68, 255),
        //                       borderRadius: BorderRadius.circular(10),
        //                     ),
        //                     child: Row(
        //                       children: [
        //                         Icon(
        //                           Icons.favorite,
        //                           color: Color.fromARGB(246, 0, 68, 255),
        //                         ),
        //                         Text(
        //                           "832",
        //                           style: TextStyle(
        //                             color: Color.fromARGB(246, 0, 68, 255),
        //                           ),
        //                         ),
        //                       ],
        //                     ),
        //                   ),
        //                   const SizedBox(width: 10),
        //                   Container(
        //                     padding: EdgeInsets.all(6),
        //                     decoration: BoxDecoration(
        //                       border: Border.all(color: Colors.grey.shade300),
        //                       borderRadius: BorderRadius.circular(10),
        //                     ),
        //                     child: Row(
        //                       children: [Icon(Icons.comment), Text("30")],
        //                     ),
        //                   ),
        //                   const SizedBox(width: 10),

        //                   Container(
        //                     padding: EdgeInsets.all(6),
        //                     decoration: BoxDecoration(
        //                       border: Border.all(color: Colors.grey.shade300),
        //                       borderRadius: BorderRadius.circular(10),
        //                     ),
        //                     child: Row(
        //                       children: [Icon(Icons.share), Text("12")],
        //                     ),
        //                   ),

        //                   const Spacer(),

        //                   Container(
        //                     padding: EdgeInsets.all(6),
        //                     decoration: BoxDecoration(
        //                       border: Border.all(color: Colors.grey.shade300),
        //                       borderRadius: BorderRadius.circular(10),
        //                     ),
        //                     child: Center(child: Icon(Icons.bookmark_border)),
        //                   ),
        //                 ],
        //               ),
        //             ],
        //           ),
        //         ),
        //         const SizedBox(height: 14),
        //         Suggestions(),
        //         const SizedBox(height: 14),
        //         Container(
        //           padding: EdgeInsets.all(15),
        //           decoration: BoxDecoration(
        //             border: Border.all(color: Colors.grey.shade300),
        //             borderRadius: BorderRadius.circular(15),
        //           ),
        //           child: Column(
        //             children: [
        //               Row(
        //                 children: [
        //                   CircleAvatar(
        //                     radius: 30,
        //                     backgroundImage: NetworkImage(
        //                       "https://fwmedia.fandomwire.com/wp-content/uploads/2025/03/21030458/minato-namikaze-1.jpg",
        //                     ),
        //                   ),
        //                   const SizedBox(width: 10),
        //                   Expanded(
        //                     child: Column(
        //                       crossAxisAlignment: CrossAxisAlignment.start,
        //                       children: [
        //                         Text(
        //                           "Minato Namikaze",
        //                           style: Theme.of(context).textTheme.titleMedium
        //                               ?.copyWith(fontWeight: FontWeight.bold),
        //                         ),
        //                         const SizedBox(height: 4),
        //                         Text(
        //                           "3m ago",
        //                           style: Theme.of(context).textTheme.bodySmall
        //                               ?.copyWith(color: Colors.grey),
        //                         ),
        //                       ],
        //                     ),
        //                   ),

        //                   // Follow button
        //                   Text(
        //                     "Follow",
        //                     style: TextStyle(
        //                       color: Color(0xFF0044FF),
        //                       fontWeight: FontWeight.bold,
        //                       fontSize: 14,
        //                     ),
        //                   ),

        //                   const SizedBox(width: 8),

        //                   IconButton(
        //                     onPressed: () {},
        //                     icon: Icon(Icons.more_vert),
        //                     padding: EdgeInsets.zero,
        //                     constraints: BoxConstraints(),
        //                   ),
        //                 ],
        //               ),
        //               const SizedBox(height: 10),
        //               Container(
        //                 padding: EdgeInsets.all(10),
        //                 decoration: BoxDecoration(
        //                   border: Border.all(color: Colors.grey.shade300),
        //                   borderRadius: BorderRadius.circular(15),
        //                 ),
        //                 child: Column(
        //                   crossAxisAlignment: CrossAxisAlignment.start,
        //                   children: [
        //                     Row(
        //                       children: [
        //                         CircleAvatar(
        //                           radius: 30,
        //                           backgroundImage: NetworkImage(
        //                             "https://static0.cbrimages.com/wordpress/wp-content/uploads/2019/12/Itachi-ANBU-Featured.jpg?w=1600&h=900&fit=crop",
        //                           ),
        //                         ),
        //                         const SizedBox(width: 12),

        //                         Expanded(
        //                           child: Column(
        //                             crossAxisAlignment:
        //                                 CrossAxisAlignment.start,
        //                             children: [
        //                               Text(
        //                                 "Itachi Uchiha",
        //                                 style: Theme.of(context)
        //                                     .textTheme
        //                                     .titleMedium
        //                                     ?.copyWith(
        //                                       fontWeight: FontWeight.bold,
        //                                     ),
        //                               ),
        //                               const SizedBox(height: 4),
        //                               Text(
        //                                 "1h ago",
        //                                 style: Theme.of(context)
        //                                     .textTheme
        //                                     .bodySmall
        //                                     ?.copyWith(color: Colors.grey),
        //                               ),
        //                             ],
        //                           ),
        //                         ),

        //                         // Follow button
        //                         Text(
        //                           "Follow",
        //                           style: TextStyle(
        //                             color: Color(0xFF0044FF),
        //                             fontWeight: FontWeight.bold,
        //                             fontSize: 14,
        //                           ),
        //                         ),

        //                         const SizedBox(width: 8),

        //                         IconButton(
        //                           onPressed: () {},
        //                           icon: Icon(Icons.more_vert),
        //                           padding: EdgeInsets.zero,
        //                           constraints: BoxConstraints(),
        //                         ),
        //                       ],
        //                     ),
        //                     const SizedBox(height: 10),
        //                     Text(
        //                       "How to be a good student",
        //                       style: Theme.of(context).textTheme.bodySmall,
        //                     ),
        //                     const SizedBox(height: 10),
        //                     Text(
        //                       "A good student stays disciplined, curious, and committed to learning. They manage their time well and ask questions when needed. Respect and consistency help them succeed.",
        //                     ),
        //                     const SizedBox(height: 10),
        //                     Container(
        //                       height: 220,
        //                       decoration: BoxDecoration(
        //                         borderRadius: BorderRadius.circular(20),
        //                         image: DecorationImage(
        //                           fit: BoxFit.cover,
        //                           image: NetworkImage(
        //                             "https://fwmedia.fandomwire.com/wp-content/uploads/2025/03/21030458/minato-namikaze-1.jpg",
        //                           ),
        //                         ),
        //                       ),
        //                     ),
        //                     const SizedBox(height: 10),
        //                     Row(
        //                       children: [
        //                         Container(
        //                           padding: EdgeInsets.all(6),
        //                           decoration: BoxDecoration(
        //                             color: Color.fromARGB(123, 0, 68, 255),
        //                             borderRadius: BorderRadius.circular(10),
        //                           ),
        //                           child: Row(
        //                             children: [
        //                               Icon(
        //                                 Icons.favorite,
        //                                 color: Color.fromARGB(246, 0, 68, 255),
        //                               ),
        //                               Text(
        //                                 "832",
        //                                 style: TextStyle(
        //                                   color: Color.fromARGB(
        //                                     246,
        //                                     0,
        //                                     68,
        //                                     255,
        //                                   ),
        //                                 ),
        //                               ),
        //                             ],
        //                           ),
        //                         ),
        //                         const SizedBox(width: 10),
        //                         Container(
        //                           padding: EdgeInsets.all(6),
        //                           decoration: BoxDecoration(
        //                             border: Border.all(
        //                               color: Colors.grey.shade300,
        //                             ),
        //                             borderRadius: BorderRadius.circular(10),
        //                           ),
        //                           child: Row(
        //                             children: [Icon(Icons.comment), Text("30")],
        //                           ),
        //                         ),
        //                         const SizedBox(width: 10),

        //                         Container(
        //                           padding: EdgeInsets.all(6),
        //                           decoration: BoxDecoration(
        //                             border: Border.all(
        //                               color: Colors.grey.shade300,
        //                             ),
        //                             borderRadius: BorderRadius.circular(10),
        //                           ),
        //                           child: Row(
        //                             children: [Icon(Icons.share), Text("12")],
        //                           ),
        //                         ),

        //                         const Spacer(),

        //                         Container(
        //                           padding: EdgeInsets.all(6),
        //                           decoration: BoxDecoration(
        //                             border: Border.all(
        //                               color: Colors.grey.shade300,
        //                             ),
        //                             borderRadius: BorderRadius.circular(10),
        //                           ),
        //                           child: Center(
        //                             child: Icon(Icons.bookmark_border),
        //                           ),
        //                         ),
        //                       ],
        //                     ),
        //                   ],
        //                 ),
        //               ),
        //             ],
        //           ),
        //         ),
        //       ],
        //     ),
        //   ),
        // ),
      );
    });
  }
}
