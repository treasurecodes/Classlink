import 'package:classlink/screens/create_post.dart';
import 'package:classlink/screens/mainhomepage.dart';
import 'package:classlink/screens/menu.dart';
import 'package:classlink/screens/messages.dart';
import 'package:classlink/screens/notifications.dart';
import 'package:flutter/material.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int currentIndex = 0;

  final List<Widget> pages = [
    MainHomePage(),
    Messages(),
    Notifications(),
    Menu(),
  ];

  Widget navItem(IconData icon, String label, int index) {
    bool active = currentIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          currentIndex = index;
        });
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: active ? Colors.blue : Colors.black),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: active ? Colors.blue : Colors.black,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: pages[currentIndex],
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        onPressed: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (ctx) => CreatePost()));
        },
        child: const Icon(Icons.add, size: 32),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: SizedBox(
          height: 2,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              /// Home
              navItem(Icons.home, "Home", 0),

              /// Messages
              navItem(Icons.chat_bubble_outline, "Messages", 1),

              const SizedBox(width: 10), // space for FAB
              /// Notifications
              navItem(Icons.notifications_none, "Notifications", 2),

              /// Menu
              navItem(Icons.grid_view, "Menu", 3),
            ],
          ),
        ),
      ),

   
    );
  }
}
