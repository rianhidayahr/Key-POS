import 'package:flutter/material.dart';
import 'package:keypos/controller/kategori_controller.dart';

class CategoryButton extends StatelessWidget {
  const CategoryButton({
    super.key,
    required this.kategori,
    required this.onPressed,
  });

  final KategoriController kategori;
  final void Function() onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 20),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: const BorderSide(
                  color: Colors.black,
                ))),
        onPressed: onPressed,
        child: Text(
          kategori.nama,
          style: const TextStyle(color: Colors.black),
        ),
      ),
    );
  }
}
