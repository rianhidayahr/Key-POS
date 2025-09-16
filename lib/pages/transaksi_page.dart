import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:keypos/component/button_drawer.dart';
import 'package:keypos/component/category_button.dart';
import 'package:keypos/component/custom_drawer.dart';
import 'package:keypos/component/font_style.dart';
import 'package:keypos/component/product_card.dart';
import 'package:keypos/component/transaksi_card.dart';
import 'package:keypos/controller/produk_controller.dart';
import 'package:keypos/controller/transaksi_controller.dart';
import 'package:keypos/service/auth_service.dart';

class TransaksiPage extends StatefulWidget {
  const TransaksiPage({super.key});

  @override
  State<TransaksiPage> createState() => _TransaksiPageState();
}

class _TransaksiPageState extends State<TransaksiPage> {
  final formatCurrency = NumberFormat.currency(locale: 'id', symbol: 'Rp ');
  DatabaseReference transaksiRef = FirebaseDatabase.instance.ref("transaksi");
  DatabaseReference userRef = FirebaseDatabase.instance.ref("karyawan");
  DatabaseReference laporanRef = FirebaseDatabase.instance.ref("laporan");

  final DateTime now = DateTime.now();

  List<TransaksiController> transaksi = [];

  bool _isLoading = false;
  String userName = '';
  String jabatan = '';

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
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          "Daftar Transaksi",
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
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 15.0,
            ),
            child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        title: const Text(
                          "Mengakhiri Shift",
                          style: CustomTextStyle.titleStyle,
                        ),
                        content: SizedBox(
                          height: 100,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "$userName | $jabatan",
                                style: CustomTextStyle.subsubTitleStyle,
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                "Apakah Ingin Mengakhiri Shift?",
                                style: CustomTextStyle.subsubTitleStyle,
                              ),
                            ],
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text(
                              'Tidak',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              setState(() {
                                _isLoading = true;
                              });
                              try {
                                final snapshot = await transaksiRef.get();
                                final data = snapshot.value as Map?;

                                if (data != null) {
                                  int totalHarga = 0;
                                  int totalJumlahProduk = 0;
                                  List<Map<String, dynamic>> produkList = [];

                                  data.forEach((key, value) {
                                    final produk =
                                        value['produk'] as List<dynamic>;
                                    produk.forEach((p) {
                                      int hargaProduk =
                                          p['harga_produk'] as int;
                                      int jumlahProduk =
                                          p['jumlah_produk'] as int;

                                      totalHarga +=
                                          (hargaProduk * jumlahProduk).toInt();
                                      totalJumlahProduk += jumlahProduk;

                                      // Tambah setiap produk ke list
                                      produkList.add({
                                        'id_produk': p['id_produk'],
                                        'nama_produk': p['nama_produk'],
                                        'harga_produk': p['harga_produk'],
                                        'jumlah_produk': p['jumlah_produk'],
                                        'keterangan': p['keterangan']
                                      });
                                    });
                                  });
                                  final String bulan =
                                      DateFormat("MMMM").format(now);
                                  final String tanggal = "${now.day}";

                                  Map<String, dynamic> dataLaporan = {
                                    "nama_kasir": userName,
                                    "jumlah_produk": totalJumlahProduk,
                                    "total_harga": totalHarga,
                                    "tanggal": tanggal,
                                    "bulan": bulan,
                                  };

                                  await laporanRef
                                      .child(bulan)
                                      .child("L$tanggal")
                                      .set(dataLaporan);
                                }

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Shift telah berakhir"),
                                  ),
                                );
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Gagal mengakhiri shift"),
                                  ),
                                );
                                print(e);
                              } finally {
                                await transaksiRef.remove();
                                setState(() {
                                  _isLoading = false;
                                });
                                Navigator.pop(context);
                              }
                            },
                            child: const Text('Ya'),
                          )
                        ],
                      );
                    },
                  );
                },
                child: const Text(
                  "Akhiri Shift",
                  style: CustomTextStyle.drawerJabatanStyle,
                )),
          )
        ],
      ),
      body: Stack(
        children: [
          Container(
            color: Colors.white,
            padding:
                const EdgeInsets.only(left: 50, right: 50, top: 10, bottom: 50),
            child: Column(
              children: [
                Expanded(
                  child: StreamBuilder(
                    stream: transaksiRef.onValue,
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        final data = snapshot.data!.snapshot.value as Map?;
                        if (data == null) {
                          return const Center(
                              child: Text("Tidak ada produk tersedia"));
                        }
                        transaksi.clear();
                        data.forEach((key, value) {
                          final transaksiItem =
                              TransaksiController.fromMap(key, value);
                          transaksi.add(transaksiItem);
                        });

                        return GridView.builder(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 0.75,
                          ),
                          itemCount: transaksi.length,
                          itemBuilder: (context, index) {
                            final item = transaksi[index];
                            return TransaksiCard(
                              item: item,
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (context) {
                                    return SafeArea(
                                      child: Container(
                                        padding: EdgeInsets.zero,
                                        child: Dialog(
                                          backgroundColor: Colors.white,
                                          child: Container(
                                            height: 500,
                                            width: 600,
                                            padding: const EdgeInsets.all(20),
                                            child: Column(
                                              children: [
                                                const Text(
                                                  "Detail Transaksi",
                                                  style: CustomTextStyle
                                                      .titleStyle,
                                                ),
                                                Text(
                                                  item.tanggal,
                                                  style: CustomTextStyle
                                                      .subsubTitleStyle,
                                                ),
                                                Text(
                                                  'Total Harga: Rp ${item.totalHarga}',
                                                  style: CustomTextStyle
                                                      .subsubTitleStyle,
                                                ),
                                                Text(
                                                  'Metode Pembayaran: ${item.metodePembayaran}',
                                                  style: CustomTextStyle
                                                      .subsubTitleStyle,
                                                ),
                                                const SizedBox(height: 10),
                                                Expanded(
                                                  child: ListView.builder(
                                                    scrollDirection:
                                                        Axis.vertical,
                                                    shrinkWrap: true,
                                                    itemCount:
                                                        item.produkList.length,
                                                    itemBuilder:
                                                        (context, index) {
                                                      final produk = item
                                                          .produkList[index];
                                                      return ListTile(
                                                        title: Text(
                                                          produk.namaProduk,
                                                          style: CustomTextStyle
                                                              .subTitleStyle,
                                                        ),
                                                        subtitle: Text(
                                                          produk.keterangan,
                                                          style: CustomTextStyle
                                                              .subsubTitleStyle,
                                                        ),
                                                        trailing: Text(
                                                          formatCurrency.format(
                                                              produk
                                                                  .hargaProduk),
                                                          style: CustomTextStyle
                                                              .subsubTitleStyle,
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            );
                          },
                        );
                      } else if (snapshot.hasError) {
                        return const Center(child: Text("Terjadi kesalahan"));
                      } else {
                        return const Center(child: CircularProgressIndicator());
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          if (_isLoading)
            Stack(
              children: [
                ModalBarrier(
                    dismissible: false, color: Colors.black.withOpacity(0.5)),
                const Center(
                  child: CircularProgressIndicator(),
                ),
              ],
            ),
        ],
      ),
      drawer: const CustomDrawer(),
    );
  }
}
