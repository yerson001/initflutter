import 'package:flutter/material.dart';

class DefaultIconBack extends StatelessWidget {
  Color color;
  EdgeInsetsGeometry? margin;

  DefaultIconBack({
    this.color = const Color.fromARGB(255, 19, 15, 15),
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.topLeft,
      margin: margin,
      child: IconButton(
        onPressed: () {
          Navigator.pop(context);
        },
        icon: Icon(Icons.arrow_back_ios, size: 35, color: color),
      ),
    );
  }
}
