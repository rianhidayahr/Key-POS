import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:keypos/component/button_drawer.dart';
import 'package:keypos/component/custom_drawer.dart';
import 'package:keypos/component/font_style.dart';
import 'package:keypos/controller/karyawan_controller.dart';

class KaryawanPage extends StatefulWidget {
  const KaryawanPage({super.key});

  @override
  State<KaryawanPage> createState() => _KaryawanPageState();
}

class _KaryawanPageState extends State<KaryawanPage> {
  DatabaseReference karyawanRef = FirebaseDatabase.instance.ref("karyawan");
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<KaryawanController> karyawan = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          "Karyawan",
          style: CustomTextStyle.titleStyle,
        ),
        leading: Builder(
          builder: (context) {
            return CustomButton(
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          },
        ),
      ),
      body: Container(
        color: Colors.white,
        padding:
            const EdgeInsets.only(left: 50, right: 50, top: 10, bottom: 50),
        child: Column(
          children: [
            const Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Nama Karyawan",
                        style: CustomTextStyle.titleStyle,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Jabatan",
                        style: CustomTextStyle.titleStyle,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Tanggal Login",
                        style: CustomTextStyle.titleStyle,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Divider(),
            Expanded(
              flex: 9,
              child: StreamBuilder(
                stream: karyawanRef.onValue,
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    final data = snapshot.data!.snapshot.value as Map?;
                    if (data == null) {
                      return const Text("Tidak ada data");
                    }
                    karyawan.clear();
                    data.forEach(
                      (key, value) {
                        final daftarKaryawan =
                            KaryawanController.fromMap(key, value);
                        karyawan.add(daftarKaryawan);
                      },
                    );

                    return ListView.builder(
                      itemCount: karyawan.length,
                      itemBuilder: (context, index) {
                        final item = karyawan[index];
                        return Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  flex: 5,
                                  child: Text(
                                    item.nama,
                                    style: CustomTextStyle.subTitleStyle,
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    item.jabatan,
                                    style: CustomTextStyle.subTitleStyle,
                                  ),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    item.waktuLogin,
                                    style: CustomTextStyle.subTitleStyle,
                                  ),
                                ),
                              ],
                            ),
                            Divider()
                          ],
                        );
                      },
                    );
                  } else if (snapshot.hasError) {
                    return const Text("Terjadi kesalahan");
                  } else {
                    return const Center(child: CircularProgressIndicator());
                  }
                },
              ),
            )
          ],
        ),
      ),
      drawer: const CustomDrawer(),
    );
  }
}
