import 'package:flutter/material.dart';

class ProfileScroller extends StatelessWidget {
  const ProfileScroller({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    List<String> images = [
      "https://fwmedia.fandomwire.com/wp-content/uploads/2025/03/21030458/minato-namikaze-1.jpg",
      "https://static.wikia.nocookie.net/naruto/images/3/3c/Obito.png/revision/latest/scale-to-width-down/300?cb=20220223050540",
      "https://i0.wp.com/www.bgeekyblog.com/wp-content/uploads/2016/06/uchiha-madara-arrives.jpg",
      "https://static0.cbrimages.com/wordpress/wp-content/uploads/2019/12/Itachi-ANBU-Featured.jpg?w=1600&h=900&fit=crop",
    ];

    return SizedBox(
      height: 130,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          Container(
            width: 90,
            margin: const EdgeInsets.only(right: 10,left: 5),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(8),
                child: const Icon(Icons.add, color: Colors.white),
              ),
            ),
          ),
          ...images.map((img) {
            return Container(
              width: 90,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                image: DecorationImage(
                  image: NetworkImage(img),
                  fit: BoxFit.cover,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
