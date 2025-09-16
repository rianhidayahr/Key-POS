import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:keypos/controller/auth_controller.dart';
import 'package:keypos/pages/dashboard.dart';
import 'package:keypos/firebase_options.dart';
import 'package:keypos/pages/inventaris_pages/inventaris_page.dart';
import 'package:keypos/pages/kasir.dart';
import 'package:keypos/login_page.dart';
import 'package:keypos/pages/produk_pages/produk_page.dart';
import 'package:keypos/pages/produk_pages/tambah_produk.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kogura POS',
      home: AuthController(),
    );
  }
}
