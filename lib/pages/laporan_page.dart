import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:keypos/component/button_drawer.dart';
import 'package:keypos/component/custom_drawer.dart';
import 'package:keypos/component/font_style.dart';

class LaporanPage extends StatefulWidget {
  const LaporanPage({super.key});

  @override
  State<LaporanPage> createState() => _LaporanPageState();
}

const List<String> bulanUrut = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December'
];

class _LaporanPageState extends State<LaporanPage> {
  DatabaseReference laporanRef = FirebaseDatabase.instance.ref('laporan');
  String? selectedBulan;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          "Laporan",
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
        padding: const EdgeInsets.symmetric(horizontal: 40),
        color: Colors.white,
        child: Column(
          children: [
            // Bagian menampilkan bulan secara horizontal
            Expanded(
              flex: 1,
              child: StreamBuilder(
                stream: laporanRef.onValue,
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    final data = snapshot.data?.snapshot.value as Map?;
                    if (data != null) {
                      // Urutkan bulan sesuai dengan daftar bulanUrut
                      final bulanList = bulanUrut
                          .where((bulan) => data.containsKey(bulan))
                          .toList();

                      return Column(
                        children: [
                          Container(
                            height: 60,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: bulanList.length,
                              itemBuilder: (context, index) {
                                final bulan = bulanList[index];
                                return InkWell(
                                  onTap: () {
                                    setState(() {
                                      selectedBulan = bulan;
                                    });
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 8),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8, horizontal: 16),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.black),
                                      color: bulan == selectedBulan
                                          ? Colors.black
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Center(
                                      child: Text(
                                        bulan,
                                        style: TextStyle(
                                          color: bulan == selectedBulan
                                              ? Colors.white
                                              : Colors.black,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          // Menampilkan laporan berdasarkan bulan yang dipilih
                          const Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: Text(
                                  "Bulan",
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  "Tanggal",
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Text(
                                  "Nama Kasir",
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  "Jumlah Produk",
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  "Pendapatan",
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                          const Divider(),
                          Expanded(
                            child: selectedBulan == null
                                ? const Center(
                                    child: Text(
                                        "Pilih bulan untuk melihat laporan"))
                                : StreamBuilder(
                                    stream: laporanRef
                                        .child(selectedBulan!)
                                        .onValue,
                                    builder: (context, snapshot) {
                                      if (snapshot.hasData) {
                                        final bulanData = snapshot
                                            .data?.snapshot.value as Map?;
                                        if (bulanData != null) {
                                          final laporanList =
                                              bulanData.values.toList();

                                          return ListView.builder(
                                            itemCount: laporanList.length,
                                            itemBuilder: (context, index) {
                                              final laporan =
                                                  laporanList[index] as Map?;
                                              if (laporan != null) {
                                                return Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 10.0),
                                                  child: Column(
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Expanded(
                                                            flex: 2,
                                                            child: Text(
                                                              laporan['bulan'],
                                                              style:
                                                                  const TextStyle(
                                                                fontSize: 20,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .normal,
                                                              ),
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                            ),
                                                          ),
                                                          Expanded(
                                                            flex: 1,
                                                            child: Text(
                                                              laporan[
                                                                  'tanggal'],
                                                              style:
                                                                  const TextStyle(
                                                                fontSize: 20,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .normal,
                                                              ),
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                            ),
                                                          ),
                                                          Expanded(
                                                            flex: 3,
                                                            child: Text(
                                                              laporan[
                                                                  'nama_kasir'],
                                                              style:
                                                                  const TextStyle(
                                                                fontSize: 20,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .normal,
                                                              ),
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                            ),
                                                          ),
                                                          Expanded(
                                                            flex: 2,
                                                            child: Text(
                                                              laporan['jumlah_produk']
                                                                  .toString(),
                                                              style:
                                                                  const TextStyle(
                                                                fontSize: 20,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .normal,
                                                              ),
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                            ),
                                                          ),
                                                          Expanded(
                                                            flex: 2,
                                                            child: Text(
                                                              NumberFormat.currency(
                                                                      locale:
                                                                          'id',
                                                                      symbol:
                                                                          'Rp ')
                                                                  .format(laporan[
                                                                      'total_harga']),
                                                              style:
                                                                  const TextStyle(
                                                                fontSize: 20,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .normal,
                                                              ),
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const Divider()
                                                    ],
                                                  ),
                                                );
                                              } else {
                                                return const SizedBox.shrink();
                                              }
                                            },
                                          );
                                        } else {
                                          return const Center(
                                              child: Text("Data kosong"));
                                        }
                                      } else if (snapshot.hasError) {
                                        return const Center(
                                            child: Text("Terjadi kesalahan"));
                                      } else {
                                        return const Center(
                                            child: CircularProgressIndicator());
                                      }
                                    },
                                  ),
                          ),
                        ],
                      );
                    } else {
                      return const Center(child: Text("Data kosong"));
                    }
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
      drawer: const CustomDrawer(),
    );
  }
}
