import 'package:flutter/material.dart';

class HelpCenter extends StatelessWidget {
  const HelpCenter({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SingleChildScrollView(
        child: SafeArea(child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0,),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.abc),
                  const SizedBox(width: 10,),
                  Text("Terms & Policies",),
                ],
              ),
            ],
          ),
        )),
      ),
    );
  }
}