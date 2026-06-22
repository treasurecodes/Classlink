import 'package:flutter/material.dart';

class PostWidget extends StatelessWidget {
  const PostWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 20),
           Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundImage: NetworkImage(
                          "https://fwmedia.fandomwire.com/wp-content/uploads/2025/03/21030458/minato-namikaze-1.jpg",
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Minato Namikaze",
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "3m ago",
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
    
                      // Follow button
                      Text(
                        "Follow",
                        style: TextStyle(
                          color: Color(0xFF0044FF),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
    
                      const SizedBox(width: 8),
    
                      IconButton(
                        onPressed: () {},
                        icon: Icon(Icons.more_vert),
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "How to be a good student",
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "A good student stays disciplined, curious, and committed to learning. They manage their time well and ask questions when needed. Respect and consistency help them succeed.",
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Color.fromARGB(123, 0, 68, 255),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.favorite,
                              color: Color.fromARGB(246, 0, 68, 255),
                            ),
                            Text(
                              "832",
                              style: TextStyle(
                                color: Color.fromARGB(246, 0, 68, 255),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [Icon(Icons.comment), Text("30")],
                        ),
                      ),
                      const SizedBox(width: 10),
    
                      Container(
                        padding: EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(children: [Icon(Icons.share), Text("12")]),
                      ),
    
                      const Spacer(),
    
                      Container(
                        padding: EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(child: Icon(Icons.bookmark_border)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        const SizedBox(height: 20),
             Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundImage: NetworkImage(
                          "https://fwmedia.fandomwire.com/wp-content/uploads/2025/03/21030458/minato-namikaze-1.jpg",
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Minato Namikaze",
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "3m ago",
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
    
                      // Follow button
                      Text(
                        "Follow",
                        style: TextStyle(
                          color: Color(0xFF0044FF),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
    
                      const SizedBox(width: 8),
    
                      IconButton(
                        onPressed: () {},
                        icon: Icon(Icons.more_vert),
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "How to be a good student",
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "A good student stays disciplined, curious, and committed to learning. They manage their time well and ask questions when needed. Respect and consistency help them succeed.",
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Color.fromARGB(123, 0, 68, 255),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.favorite,
                              color: Color.fromARGB(246, 0, 68, 255),
                            ),
                            Text(
                              "832",
                              style: TextStyle(
                                color: Color.fromARGB(246, 0, 68, 255),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [Icon(Icons.comment), Text("30")],
                        ),
                      ),
                      const SizedBox(width: 10),
    
                      Container(
                        padding: EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(children: [Icon(Icons.share), Text("12")]),
                      ),
    
                      const Spacer(),
    
                      Container(
                        padding: EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(child: Icon(Icons.bookmark_border)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
      ],
    );
  }
}