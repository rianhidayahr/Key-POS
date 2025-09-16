import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:keypos/component/button_drawer.dart';
import 'package:keypos/component/custom_drawer.dart';
import 'package:keypos/component/font_style.dart';
import 'package:keypos/controller/inventaris_controller.dart';
import 'package:keypos/controller/page_controller.dart';

class InventarisPage extends StatefulWidget {
  const InventarisPage({super.key});

  @override
  State<InventarisPage> createState() => _InventarisPageState();
}

class _InventarisPageState extends State<InventarisPage> {
  DatabaseReference inventarisRef = FirebaseDatabase.instance.ref('inventaris');

  List<InventarisController> inventaris = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          "Manajemen Inventaris",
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
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "ID",
                        style: CustomTextStyle.titleStyle,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Nama Inventaris",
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
                        "Kategori",
                        style: CustomTextStyle.titleStyle,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Stok",
                        style: CustomTextStyle.titleStyle,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        "Tambah",
                        style: CustomTextStyle.titleStyle,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              flex: 9,
              child: StreamBuilder(
                stream: inventarisRef.onValue,
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    final data = snapshot.data!.snapshot.value as Map?;
                    if (data == null) {
                      return const Text("Tidak ada data");
                    }
                    inventaris.clear();
                    data.forEach(
                      (key, value) {
                        final daftarInventaris =
                            InventarisController.fromMap(key, value);
                        inventaris.add(daftarInventaris);
                      },
                    );
                    return ListView.builder(
                      itemCount: inventaris.length,
                      itemBuilder: (BuildContext context, int index) {
                        final item = inventaris[index];
                        return Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  flex: 1,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.id,
                                        style: CustomTextStyle.subTitleStyle,
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  flex: 4,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.nama,
                                        style: CustomTextStyle.subTitleStyle,
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.kategori,
                                        style: CustomTextStyle.subTitleStyle,
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  flex: 1,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.stok.toString(),
                                        style: CustomTextStyle.subTitleStyle,
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  flex: 1,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      TextButton.icon(
                                          onPressed: () {
                                            containerTambah(context, item);
                                          },
                                          icon: const Icon(
                                            Icons.add,
                                            color: Colors.black,
                                          ),
                                          label: const Text(
                                            "Tambah",
                                            style:
                                                CustomTextStyle.paragraphStyle,
                                          ))
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Divider(),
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
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color.fromARGB(255, 0, 0, 0),
        shape: const CircleBorder(side: BorderSide.none),
        onPressed: () =>
            const MyPageController().navigateToTambahInventaris(context),
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
      drawer: CustomDrawer(),
    );
  }

  Future<dynamic> containerTambah(
      BuildContext context, InventarisController item) {
    TextEditingController tambahStok = TextEditingController();
    TextEditingController stokTotal = TextEditingController();

    return showDialog(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Container(
            padding: EdgeInsets.zero,
            child: Dialog(
              backgroundColor: Colors.white,
              child: Container(
                height: 400,
                width: 500,
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      "Tambah Stok",
                      style: CustomTextStyle.titleStyle,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      item.nama,
                      style: CustomTextStyle.subTitleStyle,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      item.kategori,
                      style: CustomTextStyle.subsubTitleStyle,
                    ),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Stok saat ini: ${item.stok.toString()}",
                            style: CustomTextStyle.subsubTitleStyle,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            "Tambah Stok",
                            style: CustomTextStyle.subsubTitleStyle,
                          ),
                          SizedBox(
                            width: 300,
                            child: TextField(
                              inputFormatters: <TextInputFormatter>[
                                FilteringTextInputFormatter.digitsOnly
                              ],
                              controller: tambahStok,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                hintText: "Jumlah stok yang ditambahkan",
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          Expanded(
                              child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                      elevation: 0,
                                      foregroundColor: Colors.white,
                                      backgroundColor: Colors.red[500],
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10))),
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                  child: const Text("Batal")),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    elevation: 0,
                                    foregroundColor: Colors.white,
                                    backgroundColor: Colors.black,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(10))),
                                onPressed: () {
                                  int stokTambah =
                                      int.tryParse(tambahStok.text) ?? 0;
                                  if (stokTambah > 0) {
                                    int stokBaru = item.stok + stokTambah;

                                    // Update stok di Firebase
                                    inventarisRef
                                        .child(item.id)
                                        .update({'stok': stokBaru}).then((_) {
                                      Navigator.of(context).pop();
                                      setState(() {});
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                            content: Text(
                                                'Stok berhasil ditambahkan!')),
                                      );
                                    }).catchError((error) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                            content: Text(
                                                'Gagal menambahkan stok!')),
                                      );
                                    });
                                  }
                                },
                                child: const Text("Tambah"),
                              ),
                            ],
                          ))
                        ],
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
  }
}
