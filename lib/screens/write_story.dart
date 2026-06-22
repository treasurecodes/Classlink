import 'package:flutter/material.dart';

class WriteStory extends StatefulWidget {
  const WriteStory({super.key});

  @override
  State<WriteStory> createState() => _WriteStoryState();
}

class _WriteStoryState extends State<WriteStory> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(toolbarHeight: 1, backgroundColor: Colors.white),
      body: Stack(
        children: [
          GestureDetector(
            onTap: () {
              _focusNode.requestFocus();
            },
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: const Color(0xFF1E4ED8),
              padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 10),
              child: Center(
                child: TextField(
                  focusNode: _focusNode,
                  maxLines: null,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    height: 1.5,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: "Type here...",
                    hintStyle: TextStyle(color: Colors.white70, fontSize: 22),
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            top: 10,
            left: 20,
            child: CircleAvatar(
              backgroundColor: Colors.black,
              child: IconButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ),
          ),

          Positioned(
            bottom: 40,
            right: 25,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white),
              ),
              child: IconButton(
                onPressed: () {},
                icon: const Icon(Icons.send, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
