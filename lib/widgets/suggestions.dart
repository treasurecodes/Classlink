import 'package:flutter/material.dart';

class Suggestions extends StatelessWidget {
  const Suggestions({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    List<String> images = [
      "https://fwmedia.fandomwire.com/wp-content/uploads/2025/03/21030458/minato-namikaze-1.jpg",
      "https://static.wikia.nocookie.net/naruto/images/3/3c/Obito.png/revision/latest/scale-to-width-down/300?cb=20220223050540",
      "https://i0.wp.com/www.bgeekyblog.com/wp-content/uploads/2016/06/uchiha-madara-arrives.jpg",
      "https://static0.cbrimages.com/wordpress/wp-content/uploads/2019/12/Itachi-ANBU-Featured.jpg?w=1600&h=900&fit=crop",
    ];

    List<String> text = ["Minato", "Obito", "Madara", "Itachi"];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Suggestions", style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 10),
        SizedBox(
          height: 180,

          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: images.length,
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 10,
                  bottom: 10,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundImage: NetworkImage(images[index]),
                    ),
                    const SizedBox(height: 4),
                    Text(text[index]),
                    ElevatedButton(
                      onPressed: () {
                        print("Button pressed!");
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF0044FF),
                      ),
                      child: Text(
                        "Follow",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
