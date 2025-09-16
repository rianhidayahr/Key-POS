import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:keypos/component/font_style.dart';
import 'package:keypos/controller/page_controller.dart';
import 'package:keypos/service/auth_service.dart';

class CustomDrawer extends StatefulWidget {
  const CustomDrawer({
    super.key,
  });

  @override
  State<CustomDrawer> createState() => _CustomDrawerState();
}

class _CustomDrawerState extends State<CustomDrawer> {
  DatabaseReference userRef = FirebaseDatabase.instance.ref('karyawan');
  String userName = "Loading....";
  String jabatan = "Loading....";

  @override
  void initState() {
    super.initState();
    _fetchUsername();
  }

  Future<void> _fetchUsername() async {
    try {
      String userUID = await AuthService().getCurrentUserUid() as String;

      // Mengambil data username dari Realtime Database
      final snapshot = await userRef.child(userUID).get();

      // Memeriksa apakah snapshot memiliki data
      if (snapshot.exists) {
        Map<String, dynamic> userData =
            Map<String, dynamic>.from(snapshot.value as Map<Object?, Object?>);

        setState(() {
          userName = userData['username'] ?? 'Unknown User';
          jabatan = userData['jabatan'] ?? 'Unknown User';
        });
      } else {
        setState(() {
          userName = 'No data available';
          jabatan = 'No data available';
        });
      }
    } catch (e) {
      setState(() {
        userName = 'Error occurred: $e';
        jabatan = 'Error occurred: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width,
            child: DrawerHeader(
              decoration: const BoxDecoration(color: Colors.teal),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(
                        Icons.close,
                        color: Colors.white,
                      )),
                  Padding(
                    padding: const EdgeInsets.only(left: 50),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userName,
                          style: CustomTextStyle.drawerNameStyle,
                        ),
                        Text(
                          jabatan,
                          style: CustomTextStyle.drawerJabatanStyle,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ListTile(
                    title: const Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Icon(Icons.home),
                        SizedBox(width: 20),
                        Text("Dashboard"),
                      ],
                    ),
                    onTap: () =>
                        const MyPageController().navigateToDashboard(context),
                  ),
                  ListTile(
                    title: const Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Icon(Icons.point_of_sale),
                        SizedBox(width: 20),
                        Text("Kasir"),
                      ],
                    ),
                    onTap: () =>
                        const MyPageController().navigateToKasir(context),
                  ),
                  ListTile(
                    title: const Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Icon(Icons.view_list_rounded),
                        SizedBox(width: 20),
                        Text("Daftar Transaksi"),
                      ],
                    ),
                    onTap: () =>
                        const MyPageController().navigateToTransaksi(context),
                  ),
                  ListTile(
                    title: const Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Icon(Icons.category),
                        SizedBox(width: 20),
                        Text("Manajemen Produk"),
                      ],
                    ),
                    onTap: () =>
                        const MyPageController().navigateToProduk(context),
                  ),
                  ListTile(
                    title: const Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Icon(Icons.inventory),
                        SizedBox(width: 20),
                        Text("Manajemen Inventaris"),
                      ],
                    ),
                    onTap: () =>
                        const MyPageController().navigateToInventaris(context),
                  ),
                  ListTile(
                    title: const Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Icon(Icons.groups),
                        SizedBox(width: 20),
                        Text("Karyawan"),
                      ],
                    ),
                    onTap: () =>
                        const MyPageController().navigateToKaryawan(context),
                  ),
                  ListTile(
                    title: const Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Icon(Icons.analytics),
                        SizedBox(width: 20),
                        Text("Laporan"),
                      ],
                    ),
                    onTap: () =>
                        const MyPageController().navigateToLaporan(context),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: FractionalOffset.bottomCenter,
            child: Column(
              children: <Widget>[
                const Divider(),
                ListTile(
                  title: const Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Icon(
                        Icons.logout,
                        color: Colors.red,
                      ),
                      SizedBox(width: 20),
                      Text(
                        "LogOut",
                        style: TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                  onTap: () {
                    AuthService().logout();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
