import 'package:flutter/material.dart';
import 'package:keypos/pages/dashboard.dart';
import 'package:keypos/pages/inventaris_pages/inventaris_page.dart';
import 'package:keypos/pages/inventaris_pages/tambah_inventaris.dart';
import 'package:keypos/pages/karyawan_page.dart';
import 'package:keypos/pages/kasir.dart';
import 'package:keypos/pages/laporan_page.dart';
import 'package:keypos/pages/produk_pages/produk_page.dart';
import 'package:keypos/pages/produk_pages/tambah_produk.dart';
import 'package:keypos/pages/transaksi_page.dart';

class MyPageController {
  const MyPageController();

  Future<void> navigateToDashboard(BuildContext context) async {
    Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const Dashboard(),
        ));
  }

  Future<void> navigateToKasir(BuildContext context) async {
    Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const Kasir(),
        ));
  }

  Future<void> navigateToProduk(BuildContext context) async {
    Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const ProductPage(),
        ));
  }

  Future<void> navigateToInventaris(BuildContext context) async {
    Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const InventarisPage(),
        ));
  }

  Future<void> navigateToKaryawan(BuildContext context) async {
    Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const KaryawanPage(),
        ));
  }

  Future<void> navigateToTransaksi(BuildContext context) async {
    Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const TransaksiPage(),
        ));
  }

  Future<void> navigateToTambahProduk(BuildContext context) async {
    Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const TambahProduk(),
        ));
  }

  Future<void> navigateToTambahInventaris(BuildContext context) async {
    Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const TambahInventaris(),
        ));
  }

  Future<void> navigateToLaporan(BuildContext context) async {
    Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const LaporanPage(),
        ));
  }
}
