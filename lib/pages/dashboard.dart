import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:keypos/component/button_drawer.dart';
import 'package:keypos/component/custom_drawer.dart';
import 'package:keypos/component/dashboard_container.dart';
import 'package:keypos/component/font_style.dart';
import 'package:keypos/service/auth_service.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  DatabaseReference userRef = FirebaseDatabase.instance.ref('karyawan');
  DatabaseReference laporanRef =
      FirebaseDatabase.instance.ref('laporan/September');
  DatabaseReference produkRef = FirebaseDatabase.instance.ref('produk');
  DatabaseReference inventoriRef = FirebaseDatabase.instance.ref('inventaris');

  String userName = "Loading....";
  String jabatan = "Loading....";
  int dailyIncome = 0;
  int monthlyIncome = 0;
  int purchaseCount = 0;
  int purchaseAmount = 0;
  int totalInventaris = 0;
  int totalProduk = 0;

  @override
  void initState() {
    super.initState();
    _fetchUsername();
    _fetchLaporanData();
    _fetchInventoryData();
  }

  Future<void> _fetchUsername() async {
    try {
      String userUID = await AuthService().getCurrentUserUid() as String;

      final snapshot = await userRef.child(userUID).get();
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

  Future<void> _fetchLaporanData() async {
    try {
      final snapshot = await laporanRef.get();
      if (snapshot.exists) {
        int totalIncome = 0;
        int totalProdukTerjual = 0;
        int transaksi = 0;

        Map<String, dynamic> laporanData =
            Map<String, dynamic>.from(snapshot.value as Map<Object?, Object?>);

        laporanData.forEach((key, value) {
          Map<String, dynamic> laporan = Map<String, dynamic>.from(value);
          totalIncome += laporan['total_harga'] as int;
          totalProdukTerjual += laporan['jumlah_produk'] as int;
          transaksi++;
        });

        setState(() {
          dailyIncome =
              totalIncome; // Anda bisa menggunakan logika tambahan untuk hanya mengambil transaksi harian
          monthlyIncome = totalIncome;
          purchaseCount = transaksi;
          purchaseAmount = totalProdukTerjual;
        });
      }
    } catch (e) {
      print('Error fetching laporan: $e');
    }
  }

  Future<void> _fetchInventoryData() async {
    try {
      final inventoriSnapshot = await inventoriRef.get();
      final produkSnapshot = await produkRef.get();

      if (inventoriSnapshot.exists && produkSnapshot.exists) {
        setState(() {
          totalInventaris = (inventoriSnapshot.value as Map).length;
          totalProduk = (produkSnapshot.value as Map).length;
        });
      }
    } catch (e) {
      print('Error fetching inventory or product data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          "Dashboard",
          style: CustomTextStyle.titleStyle,
        ),
        leading: Builder(builder: (context) {
          return CustomButton(
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          );
        }),
      ),
      body: Container(
        color: Colors.white,
        padding:
            const EdgeInsets.only(left: 100, right: 100, top: 10, bottom: 50),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  userName,
                  style: CustomTextStyle.titleStyle,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: SizedBox(
                    height: 30,
                    child: VerticalDivider(
                      color: Colors.black,
                    ),
                  ),
                ),
                Text(
                  jabatan,
                  style: CustomTextStyle.subTitleStyle,
                ),
              ],
            ),
            const SizedBox(
              height: 20,
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    flex: 4,
                    child: DashboardContainer(
                      height: 300,
                      child: Column(
                        children: [
                          const Text(
                            "Sales Overview",
                            style: CustomTextStyle.titleStyle,
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  const Text(
                                    "Daily Income",
                                    style: CustomTextStyle.subsubTitleStyle,
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  Text(
                                    NumberFormat.currency(
                                            locale: 'id', symbol: 'Rp ')
                                        .format(dailyIncome),
                                    style: CustomTextStyle.paragraphStyle,
                                  ),
                                ],
                              ),
                              Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  const Text(
                                    "Monthly Income",
                                    style: CustomTextStyle.subsubTitleStyle,
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  Text(
                                    NumberFormat.currency(
                                            locale: 'id', symbol: 'Rp ')
                                        .format(dailyIncome),
                                    style: CustomTextStyle.paragraphStyle,
                                  ),
                                ],
                              )
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(
                    width: 30,
                  ),
                  Expanded(
                    flex: 4,
                    child: DashboardContainer(
                      height: 300,
                      child: Column(
                        children: [
                          Text(
                            "Purchase Overview (Daily)",
                            style: CustomTextStyle.titleStyle,
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Column(
                                children: [
                                  const Text(
                                    "Number Of Purchases",
                                    style: CustomTextStyle.subsubTitleStyle,
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  Text(
                                    "$purchaseCount",
                                    style: CustomTextStyle.paragraphStyle,
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  const Text(
                                    "Purchase Amount (Products)",
                                    style: CustomTextStyle.subsubTitleStyle,
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  Text(
                                    "$purchaseAmount",
                                    style: CustomTextStyle.paragraphStyle,
                                  ),
                                ],
                              )
                            ],
                          )
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: DashboardContainer(
                      height: 300,
                      child: Column(
                        children: [
                          const Text(
                            "Stock",
                            style: CustomTextStyle.titleStyle,
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Column(
                                children: [
                                  const Text(
                                    "Number of Inventory Items",
                                    style: CustomTextStyle.subsubTitleStyle,
                                  ),
                                  Text(
                                    "$totalInventaris",
                                    style: CustomTextStyle.subsubTitleStyle,
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  const Text(
                                    "Number of Products",
                                    style: CustomTextStyle.subsubTitleStyle,
                                  ),
                                  Text(
                                    "$totalProduk",
                                    style: CustomTextStyle.subsubTitleStyle,
                                  ),
                                ],
                              )
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      drawer: CustomDrawer(),
    );
  }
}
