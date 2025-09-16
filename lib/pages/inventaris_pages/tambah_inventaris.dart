import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:keypos/component/font_style.dart';

class TambahInventaris extends StatefulWidget {
  const TambahInventaris({super.key});

  @override
  State<TambahInventaris> createState() => _TambahInventarisState();
}

class _TambahInventarisState extends State<TambahInventaris> {
  final dbRef = FirebaseDatabase.instance.ref('inventaris');
  String newId = "I000";
  bool _isLoading = false;

  Future inventarisIdMaker() async {
    try {
      final snapshot = await dbRef.get();

      if (snapshot.exists) {
        Map<dynamic, dynamic> produkMap =
            snapshot.value as Map<dynamic, dynamic>;

        List<String> produkIds = produkMap.keys.cast<String>().toList();
        produkIds.sort();

        String lastId = produkIds.last;

        int currentIdNumber = int.parse(lastId.substring(1));

        int newIdNumber = currentIdNumber + 1;
        newId = 'I${newIdNumber.toString().padLeft(3, '0')}';
        setState(() {});
      }
    } catch (e) {
      print(e);
    }
  }

  TextEditingController namaInventaris = TextEditingController();
  TextEditingController kategoriInventaris = TextEditingController();
  TextEditingController jumlahStok = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            title: const Text(
              "Tambah Produk",
              style: CustomTextStyle.titleStyle,
            ),
            automaticallyImplyLeading: false,
          ),
          body: Container(
              color: Colors.white,
              padding: const EdgeInsets.only(
                  top: 20, left: 20, right: 20, bottom: 50),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 250,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Nama Inventaris",
                              style: CustomTextStyle.paragraphStyle,
                            ),
                            Container(
                              decoration: BoxDecoration(
                                  color:
                                      const Color.fromARGB(255, 255, 255, 255),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all()),
                              child: TextField(
                                controller: namaInventaris,
                                decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.all(10)),
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              "Kategori",
                              style: CustomTextStyle.paragraphStyle,
                            ),
                            Container(
                              decoration: BoxDecoration(
                                  color:
                                      const Color.fromARGB(255, 255, 255, 255),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all()),
                              child: TextField(
                                controller: kategoriInventaris,
                                decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.all(10)),
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              "Stok",
                              style: CustomTextStyle.paragraphStyle,
                            ),
                            Container(
                              decoration: BoxDecoration(
                                  color:
                                      const Color.fromARGB(255, 255, 255, 255),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all()),
                              child: TextField(
                                keyboardType: TextInputType.number,
                                controller: jumlahStok,
                                inputFormatters: <TextInputFormatter>[
                                  FilteringTextInputFormatter.digitsOnly
                                ],
                                decoration: const InputDecoration(
                                    prefix: Text(""),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.all(10)),
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                  Expanded(
                      child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: Colors.red[400],
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10))),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Padding(
                          padding: EdgeInsets.all(10.0),
                          child: Text(
                            "Batal",
                            style: CustomTextStyle.drawerNameStyle,
                          ),
                        ),
                      ),
                      const SizedBox(width: 40),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10))),
                        onPressed: () async {
                          setState(() {
                            _isLoading = true;
                          });

                          try {
                            await inventarisIdMaker();
                            Map<String, dynamic> inventarisData = {
                              'id_inventaris': newId,
                              'nama': namaInventaris.text,
                              'stok': int.parse(jumlahStok.text),
                              'kategori': kategoriInventaris.text
                            };
                            await dbRef.child(newId).set(inventarisData);

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    "Produk ${namaInventaris.text} dengan ID $newId berhasil ditambahkan"),
                              ),
                            );
                          } catch (e) {
                            print(e);
                          } finally {
                            setState(() {
                              _isLoading = false;
                            });
                            Navigator.pop(context);
                          }
                        },
                        child: const Padding(
                          padding: EdgeInsets.all(10.0),
                          child: Text(
                            "Tambah",
                            style: CustomTextStyle.drawerNameStyle,
                          ),
                        ),
                      ),
                    ],
                  ))
                ],
              )),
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
    );
  }
}
