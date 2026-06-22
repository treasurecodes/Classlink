import 'package:flutter/material.dart';

class Intro extends StatelessWidget {
  const Intro({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(left: 28.0, top: 70),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 0.45 * height),
              Image.asset("assets/images/logo1.png"),
              const SizedBox(height: 20),

              Text(
                "Connect, share",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 40),
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Text(
                    "and",
                    style: TextStyle(fontWeight: FontWeight.w400, fontSize: 40),
                  ),
                  Text(
                    " grow ",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 40),
                  ),
                  Text(
                    " with ",
                    style: TextStyle(fontWeight: FontWeight.w400, fontSize: 40),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Text(
                    "students ",
                    style: TextStyle(
                      color: Color(0xFF0044FF),
                      fontWeight: FontWeight.bold,
                      fontSize: 40,
                    ),
                  ),
                  Text(
                    " like ",
                    style: TextStyle(fontWeight: FontWeight.w400, fontSize: 40),
                  ),
                  Text(
                    " you",
                    style: TextStyle(fontWeight: FontWeight.w400, fontSize: 40),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  print("Button pressed!");
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF0044FF),
                  fixedSize: Size(300, 60),
                ),
                child: Text(
                  "Get started",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
