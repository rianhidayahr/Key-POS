import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:keypos/component/category_button.dart';
import 'package:keypos/component/custom_appbar.dart';
import 'package:keypos/component/custom_drawer.dart';
import 'package:keypos/component/font_style.dart';
import 'package:keypos/component/product_card.dart';
import 'package:keypos/controller/kategori_controller.dart';
import 'package:keypos/controller/produk_controller.dart';
import 'package:keypos/controller/temp_transaksi.dart';
import 'package:keypos/service/auth_service.dart';

class Kasir extends StatefulWidget {
  const Kasir({super.key});

  @override
  State<Kasir> createState() => _KasirState();
}

class _KasirState extends State<Kasir> {
  DatabaseReference produkRef = FirebaseDatabase.instance.ref("produk");
  DatabaseReference transaksiTempRef = FirebaseDatabase.instance.ref("temp");
  DatabaseReference kategoriRef = FirebaseDatabase.instance.ref('kategori');
  DatabaseReference transaksiRef = FirebaseDatabase.instance.ref('transaksi');
  DatabaseReference userRef = FirebaseDatabase.instance.ref('karyawan');

  List<Produk> produk = [];
  List<KategoriController> kategori = [];
  List<TempTransaksi> tempTransaksi = [];
  List<Map<String, dynamic>> listProduk = [];

  final formatCurrency = NumberFormat.currency(locale: 'id', symbol: 'Rp ');

  // String namaKasir = "";
  DateTime now = DateTime.now();
  String tempId = "T000";
  String transactionId = "TR000";
  String userName = "Loading....";
  int jumlahProduk = 0;
  int totalHarga = 0;

  @override
  void initState() {
    super.initState();
    _fetchUsername();
    _getJumlahProduk();
    transaksiIdMaker();
  }

  Future<void> _getJumlahProduk() async {
    try {
      final snapshot = await transaksiTempRef.get();

      // Memeriksa apakah snapshot memiliki data
      if (snapshot.exists) {
        // Mengambil data sebagai Map
        Map<dynamic, dynamic> tempData =
            snapshot.value as Map<dynamic, dynamic>;

        // Menghitung jumlah produk
        int jumlah = tempData.length;
        int total = 0;

        tempData.forEach(
          (key, value) {
            int harga = value['harga'] as int;
            total += harga;
          },
        );

        setState(() {
          jumlahProduk = jumlah;
          totalHarga = total;
        });
      } else {
        setState(() {
          jumlahProduk = 0;
          totalHarga = 0;
        });
      }
    } catch (e) {
      print('Error occurred: $e');
      // Jika ada error, kembalikan 0 atau bisa tambahkan logika lain
      setState(() {
        jumlahProduk = 0;
        totalHarga = 0;
      });
    }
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
        });
      } else {
        setState(() {
          userName = 'No data available';
        });
      }
    } catch (e) {
      setState(() {
        userName = 'Error occurred: $e';
      });
    }
  }

  Future tempIdMaker() async {
    try {
      final snapshot = await transaksiTempRef.get();

      if (snapshot.exists) {
        Map<dynamic, dynamic> produkMap =
            snapshot.value as Map<dynamic, dynamic>;

        List<String> produkIds = produkMap.keys.cast<String>().toList();
        produkIds.sort();

        String lastId = produkIds.last;

        int currentIdNumber = int.parse(lastId.substring(1));

        int newIdNumber = currentIdNumber + 1;
        tempId = 'T${newIdNumber.toString().padLeft(3, '0')}';
        setState(() {});
      }
    } catch (e) {
      print(e);
    }
  }

  Future transaksiIdMaker() async {
    try {
      final snapshot = await transaksiRef.get();

      if (snapshot.exists) {
        Map<dynamic, dynamic> produkMap =
            snapshot.value as Map<dynamic, dynamic>;

        List<String> produkIds = produkMap.keys.cast<String>().toList();
        produkIds.sort();

        String lastId = produkIds.last;

        int currentIdNumber = int.parse(lastId.substring(2));

        int newIdNumber = currentIdNumber + 1;

        setState(() {
          transactionId = 'TR${newIdNumber.toString().padLeft(3, '0')}';
        });
      }
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    String formattedDate = DateFormat('MMMM dd, yyyy').format(now);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const MyAppBar(
        pageName: "Kasir",
      ),
      body: Container(
        color: Colors.white,
        child: Column(
          children: [
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: Padding(
                      padding:
                          const EdgeInsets.only(top: 56, left: 20, right: 20),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.only(top: 10),
                            height: 40,
                            child: StreamBuilder(
                              stream: kategoriRef.onValue,
                              builder: (context, snapshot) {
                                if (snapshot.hasData) {
                                  final data =
                                      snapshot.data!.snapshot.value as Map?;
                                  if (data == null) {
                                    return const Text("Tidak ada data");
                                  }
                                  kategori.clear();
                                  data.forEach((key, value) {
                                    final kategoriItem = KategoriController(
                                      key,
                                      value['nama'],
                                    );
                                    kategori.add(kategoriItem);
                                  });
                                  return ListView.builder(
                                    // shrinkWrap: true,
                                    itemCount: data.length,
                                    scrollDirection: Axis.horizontal,
                                    itemBuilder: (context, index) {
                                      final item = kategori[index];
                                      return CategoryButton(
                                        kategori: item,
                                        onPressed: () {},
                                      );
                                    },
                                  );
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
                          Expanded(
                            child: StreamBuilder(
                              stream: produkRef.onValue,
                              builder: (context, snapshot) {
                                if (snapshot.hasData) {
                                  final data =
                                      snapshot.data!.snapshot.value as Map?;
                                  if (data == null) {
                                    return const Center(
                                        child:
                                            Text("Tidak ada produk tersedia"));
                                  }
                                  produk.clear();
                                  data.forEach((key, value) {
                                    final produkItem = Produk(
                                      key,
                                      value["harga"],
                                      value["nama"],
                                      value["deskripsi"],
                                      value["id_produk"],
                                      value["kategori_produk"],
                                      value["imageUrl"],
                                      value["imageName"],
                                    );
                                    produk.add(produkItem);
                                  });

                                  return GridView.builder(
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 4,
                                      crossAxisSpacing: 10,
                                      mainAxisSpacing: 10,
                                      childAspectRatio: 0.75,
                                    ),
                                    itemCount: produk.length,
                                    itemBuilder: (context, index) {
                                      final item = produk[index];
                                      return ProductCard(
                                        item: item,
                                        onTap: () {
                                          modalTambahPesanan(context, item);
                                        },
                                      );
                                    },
                                  );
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
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black26),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 10),
                            height: 120,
                            color: Colors.teal,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                const Expanded(
                                  child: Center(
                                    child: Text(
                                      "Pesanan",
                                      style: CustomTextStyle.drawerNameStyle,
                                    ),
                                  ),
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Nama Kasir : $userName",
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 18),
                                    ),
                                    Text(
                                      transactionId,
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 18),
                                    ),
                                    Text(
                                      formattedDate,
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 18),
                                    ),
                                  ],
                                )
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 6,
                            child: Container(
                              color: Colors.white,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 15),
                              child: StreamBuilder(
                                stream: transaksiTempRef.onValue,
                                builder: (context, snapshot) {
                                  if (snapshot.hasData) {
                                    final data =
                                        snapshot.data!.snapshot.value as Map?;
                                    if (data == null) {
                                      return const Center(
                                          child: Text(
                                              "Tidak ada produk tersedia"));
                                    }

                                    tempTransaksi.clear();
                                    data.forEach((key, value) {
                                      final produkItem = TempTransaksi(
                                          key,
                                          value["harga"],
                                          value["jumlah_produk"],
                                          value["keterangan"],
                                          value["nama_produk"],
                                          value["id_produk"]);
                                      tempTransaksi.add(produkItem);
                                    });

                                    return ListView.builder(
                                      itemCount: tempTransaksi.length,
                                      itemBuilder: (context, index) {
                                        final item = tempTransaksi[index];
                                        return Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            ListTile(
                                              contentPadding: EdgeInsets.zero,
                                              dense: true,
                                              title: Text(
                                                item.namaProduk,
                                                style: CustomTextStyle
                                                    .subsubTitleStyle,
                                              ),
                                              subtitle: Text(
                                                "Keterangan: ${item.keterangan}",
                                              ),
                                              trailing: Text(
                                                formatCurrency
                                                    .format(item.harga),
                                                style: const TextStyle(
                                                    fontSize: 16),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    );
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
                          ),
                          Expanded(
                            flex: 2,
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              width: double.infinity,
                              color: Colors.teal,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "Total",
                                        style: CustomTextStyle.drawerNameStyle,
                                      ),
                                      Text(
                                        formatCurrency.format(totalHarga),
                                        style:
                                            CustomTextStyle.drawerJabatanStyle,
                                      ),
                                    ],
                                  ),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          elevation: 0,
                                          backgroundColor: Colors.black87,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                        ),
                                        onPressed: () async {
                                          await _getJumlahProduk();
                                          modalPembayaran(
                                            context,
                                            () {
                                              setState(() {
                                                totalHarga = 0;
                                              });
                                            },
                                          );
                                        },
                                        child: const Padding(
                                          padding: EdgeInsets.all(10.0),
                                          child: Text(
                                            "Bayar",
                                            style: CustomTextStyle
                                                .drawerJabatanStyle,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
      drawer: const CustomDrawer(),
    );
  }

  Future<dynamic> modalPembayaran(
      BuildContext context, VoidCallback onPaymentSuccess) {
    bool qris = false;
    bool cash = false;
    bool debit = false;
    String metodePembayaran = "";
    String tanggal = DateFormat('dd MMMM').format(now);
    // String tanggal = DateFormat('dd').format(now);
    String waktu = DateFormat('Hm').format(now);

    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return SafeArea(
              child: Container(
                padding: const EdgeInsets.all(0),
                child: Dialog(
                  backgroundColor: Colors.white,
                  shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10))),
                  child: Container(
                    height: 400,
                    width: 600,
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Text(
                          "Pembayaran",
                          style: CustomTextStyle.titleStyle,
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            children: [
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Nama Kasir",
                                    style: CustomTextStyle.subsubTitleStyle,
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    "Jumlah Produk",
                                    style: CustomTextStyle.subsubTitleStyle,
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    "Total Harga",
                                    style: CustomTextStyle.subsubTitleStyle,
                                  ),
                                ],
                              ),
                              const SizedBox(width: 10),
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ":",
                                    style: CustomTextStyle.subsubTitleStyle,
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    ":",
                                    style: CustomTextStyle.subsubTitleStyle,
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    ":",
                                    style: CustomTextStyle.subsubTitleStyle,
                                  ),
                                ],
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    userName,
                                    style: CustomTextStyle.subsubTitleStyle,
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    jumlahProduk.toString(),
                                    style: CustomTextStyle.subsubTitleStyle,
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    totalHarga.toString(),
                                    style: CustomTextStyle.subsubTitleStyle,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Center(
                          child: Text(
                            "Pilih Metode Pembayaran",
                            style: CustomTextStyle.subTitleStyle,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    qris ? Colors.black : Colors.white,
                                foregroundColor:
                                    qris ? Colors.white : Colors.black,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    side: const BorderSide(
                                      color: Colors.black,
                                    )),
                              ),
                              onPressed: () {
                                setState(() {
                                  qris = true;
                                  cash = false;
                                  debit = false;
                                });
                              },
                              child: const Text("Qris"),
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    cash ? Colors.black : Colors.white,
                                foregroundColor:
                                    cash ? Colors.white : Colors.black,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    side: const BorderSide(
                                      color: Colors.black,
                                    )),
                              ),
                              onPressed: () {
                                setState(() {
                                  qris = false;
                                  cash = true;
                                  debit = false;
                                });
                              },
                              child: const Text("Cash"),
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    debit ? Colors.black : Colors.white,
                                foregroundColor:
                                    debit ? Colors.white : Colors.black,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    side: const BorderSide(
                                      color: Colors.black,
                                    )),
                              ),
                              onPressed: () {
                                setState(() {
                                  qris = false;
                                  cash = false;
                                  debit = true;
                                });
                              },
                              child: const Text("Debit"),
                            ),
                          ],
                        ),
                        const SizedBox(height: 40),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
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
                                padding: EdgeInsets.all(5.0),
                                child: Text(
                                  "Batal",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 18),
                                ),
                              ),
                            ),
                            const SizedBox(width: 20),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  elevation: 0,
                                  backgroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10))),
                              onPressed: () async {
                                if (qris == true ||
                                    cash == true ||
                                    debit == true) {
                                  if (qris == true) {
                                    metodePembayaran = "Qris";
                                  } else if (cash == true) {
                                    metodePembayaran = "Cash";
                                  } else if (debit == true) {
                                    metodePembayaran = "Debit";
                                  }

                                  try {
                                    await transaksiIdMaker();
                                    listProduk.clear();
                                    for (var data in tempTransaksi) {
                                      listProduk.add({
                                        'id_produk': data.idProduk,
                                        'nama_produk': data.namaProduk,
                                        'jumlah_produk': data.jumlahProduk,
                                        'harga_produk': data.harga,
                                        'keterangan': data.keterangan,
                                      });
                                    }
                                    Map<String, dynamic> transaksiItems = {
                                      'waktu': waktu,
                                      'metode_pembayaran': metodePembayaran,
                                      'tanggal': tanggal,
                                      'jumlah_produk': jumlahProduk,
                                      'total_harga': totalHarga,
                                      'nama_kasir': userName,
                                      'produk': listProduk,
                                    };

                                    await transaksiRef
                                        .child(transactionId)
                                        .set(transaksiItems);

                                    onPaymentSuccess();

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("Transaksi Telah Masuk"),
                                      ),
                                    );
                                  } catch (e) {
                                    print(e);
                                  } finally {
                                    transaksiTempRef.remove();
                                    transaksiIdMaker();
                                    Navigator.pop(context);
                                  }
                                }
                              },
                              child: const Padding(
                                padding: EdgeInsets.all(5.0),
                                child: Text(
                                  "Bayar",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 18),
                                ),
                              ),
                            ),
                          ],
                        )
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
  }

  Future<dynamic> modalTambahPesanan(BuildContext context, Produk item) {
    bool lessSugar = false;
    bool normalSugar = false;
    bool lessIce = false;
    bool normalIce = false;
    String sugar = "";
    String ice = "";

    return showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Container(
              padding: const EdgeInsets.all(16),
              height: 600,
              width: 500,
              decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(40),
                      topRight: Radius.circular(40))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(item.nama,
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text("Harga: Rp ${item.harga}"),
                  const SizedBox(height: 10),
                  const Text(
                    "Sugar",
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor:
                                lessSugar ? Colors.black : Colors.white,
                            foregroundColor:
                                lessSugar ? Colors.white : Colors.black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: const BorderSide(
                                  color: Colors.black,
                                ))),
                        onPressed: () {
                          setState(() {
                            lessSugar = true;
                            normalSugar = false;
                          });
                        },
                        child: const Text("Less Sugar"),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor:
                                normalSugar ? Colors.black : Colors.white,
                            foregroundColor:
                                normalSugar ? Colors.white : Colors.black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: const BorderSide(
                                  color: Colors.black,
                                ))),
                        onPressed: () {
                          setState(() {
                            lessSugar = false;
                            normalSugar = true;
                          });
                        },
                        child: const Text("Normal"),
                      ),
                    ],
                  ),
                  const Text(
                    "Ice",
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor:
                                lessIce ? Colors.black : Colors.white,
                            foregroundColor:
                                lessIce ? Colors.white : Colors.black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: const BorderSide(
                                  color: Colors.black,
                                ))),
                        onPressed: () {
                          setState(() {
                            lessIce = true;
                            normalIce = false;
                          });
                        },
                        child: const Text("Less Ice"),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor:
                                normalIce ? Colors.black : Colors.white,
                            foregroundColor:
                                normalIce ? Colors.white : Colors.black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: const BorderSide(
                                  color: Colors.black,
                                ))),
                        onPressed: () {
                          setState(() {
                            lessIce = false;
                            normalIce = true;
                          });
                        },
                        child: const Text("Normal"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.black),
                    onPressed: () async {
                      try {
                        if (lessSugar == true) {
                          sugar = "Less Sugar";
                        } else {
                          sugar = "Normal";
                        }
                        if (lessIce == true) {
                          ice = "Less Ice";
                        } else {
                          ice = "Normal";
                        }
                        await tempIdMaker();
                        print("Sugar : $sugar\n Ice : $ice\n");
                        Map<String, dynamic> tempItem = {
                          'nama_produk': item.nama,
                          'harga': item.harga,
                          'id_produk': item.id,
                          'keterangan': "$sugar, $ice",
                          'jumlah_produk': 1
                        };
                        transaksiTempRef.child(tempId).set(tempItem);
                        _getJumlahProduk();
                        setState(() {});
                      } catch (e) {
                        print(e);
                      }
                      Navigator.pop(context); // Tutup modal
                    },
                    child: const Text(
                      "Tambahkan",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
