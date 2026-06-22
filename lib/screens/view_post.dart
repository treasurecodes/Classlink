import 'package:flutter/material.dart';

class ViewPost extends StatelessWidget {
  const ViewPost({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.arrow_back),
                  SizedBox(width: 20),
                  Text(
                    "Minato Namikaze's Post",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(horizontal: 16),
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundImage: NetworkImage(
                          "https://fwmedia.fandomwire.com/wp-content/uploads/2025/03/21030458/minato-namikaze-1.jpg",
                        ),
                      ),
                      SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                "Minato Namikaze",
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              SizedBox(width: 6),
                              Text("•"),
                              SizedBox(width: 6),
                              Text(
                                "Follow",
                                style: TextStyle(color: Colors.blue),
                              ),
                            ],
                          ),
                          Text("1h ago", style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                      Spacer(),
                      Icon(Icons.more_horiz),
                    ],
                  ),
                  SizedBox(height: 14),

                  Text(
                    "How to be a good student",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  SizedBox(height: 8),

                  Text(
                    "A good student stays disciplined, curious, and committed to learning.",
                  ),
                  SizedBox(height: 12),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadiusGeometry.circular(14),
                        child: Image.network(
                          "https://static0.cbrimages.com/wordpress/wp-content/uploads/2019/12/Itachi-ANBU-Featured.jpg?w=1600&h=900&fit=crop",
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.play_arrow, size: 30),
                      ),
                    ],
                  ),

                  /// ACTION ROW
                  Row(
                    children: [
                      Icon(Icons.favorite, color: Colors.blue),
                      const SizedBox(width: 6),
                      Text("832"),
                      const SizedBox(width: 20),
                      Icon(Icons.chat_bubble_outline),
                      const SizedBox(width: 6),
                      Text("27"),
                      const SizedBox(width: 20),
                      Icon(Icons.share),
                      SizedBox(width: 6),
                      Text("9"),

                      Spacer(),

                      Text("20.1k Views"),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text(
                    "Comments",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 16),
                children: [
                  commentTile(
                    "https://fwmedia.fandomwire.com/wp-content/uploads/2025/03/21030458/minato-namikaze-1.jpg",
                    "Jasper Edward",
                    "Blah blah blah blah blah blah blah",
                  ),

                  commentTile(
                    "https://static0.cbrimages.com/wordpress/wp-content/uploads/2019/12/Itachi-ANBU-Featured.jpg?w=1600&h=900&fit=crop",
                    "Jane West",
                    "Be respectful to your lecturers/teachers or else.",
                  ),
                ],
              ),
            ),

            Container(
              padding: EdgeInsets.all(12),
              margin: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.black12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: "Comment here...",
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  Icon(Icons.send, color: Colors.blue),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget commentTile(String image, String name, String comment) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(radius: 18, backgroundImage: NetworkImage(image)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(name, style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(width: 6),
                    Text("• Follow", style: TextStyle(color: Colors.blue)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(comment),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.favorite_border, size: 18),
                    SizedBox(width: 4),
                    Text("1"),
                    SizedBox(width: 10),
                    Text("Reply", style: TextStyle(color: Colors.blue)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
