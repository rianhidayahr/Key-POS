import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({super.key, required this.onPressed});

  final void Function() onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      width: 46,
      margin: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.teal, // Warna latar belakang button
        borderRadius: BorderRadius.circular(40.0), // Sudut membulat
      ),
      child: IconButton(
        icon: const Icon(
          Icons.menu,
          size: 25,
        ), // Ikon menu (tiga garis horizontal)
        color: Colors.white, // Warna ikon
        onPressed: onPressed,
      ),
    );
  }
}
