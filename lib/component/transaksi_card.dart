import 'package:flutter/material.dart';
import 'package:keypos/controller/produk_controller.dart';
import 'package:keypos/controller/transaksi_controller.dart';

class TransaksiCard extends StatelessWidget {
  const TransaksiCard({
    super.key,
    required this.item,
    this.onTap,
  });

  final TransaksiController item;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Card(
        color: Colors.white,
        elevation: 1,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Colors.black54),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Expanded(
                  flex: 6,
                  child: Center(
                    child: Text(
                      item.key,
                      style: const TextStyle(fontSize: 32),
                    ),
                  )),
              // const SizedBox(height: 8),
              Expanded(
                flex: 4,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      item.tanggal,
                      style: const TextStyle(
                          fontWeight: FontWeight.w500, fontSize: 18),
                    ),
                    Text(
                      item.waktu,
                      style: const TextStyle(
                          fontWeight: FontWeight.w500, fontSize: 18),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
