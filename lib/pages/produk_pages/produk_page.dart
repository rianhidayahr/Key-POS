import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:keypos/component/button_drawer.dart';
import 'package:keypos/component/category_button.dart';
import 'package:keypos/component/custom_drawer.dart';
import 'package:keypos/component/font_style.dart';
import 'package:keypos/component/product_card.dart';
import 'package:keypos/controller/kategori_controller.dart';
import 'package:keypos/controller/page_controller.dart';
import 'package:keypos/controller/produk_controller.dart';
import 'package:keypos/pages/produk_pages/edit_produk.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  DatabaseReference ref = FirebaseDatabase.instance.ref("produk");
  DatabaseReference kategoriRef = FirebaseDatabase.instance.ref('kategori');

  List<Produk> produk = [];
  List<KategoriController> kategori = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          "Manajemen Produk",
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
            const EdgeInsets.only(left: 50, right: 50, top: 10, bottom: 50),
        child: Column(
          children: [
            Expanded(
              flex: 1,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    "Kategori : ",
                    style: CustomTextStyle.subsubTitleStyle,
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.only(top: 10),
                      height: 40,
                      child: StreamBuilder(
                        stream: kategoriRef.onValue,
                        builder: (context, snapshot) {
                          if (snapshot.hasData) {
                            final data = snapshot.data!.snapshot.value as Map?;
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
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 9,
              child: StreamBuilder(
                stream: ref.onValue,
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    final data = snapshot.data!.snapshot.value as Map?;
                    if (data == null) {
                      return const Center(
                          child: Text("Tidak ada produk tersedia"));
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
                        crossAxisCount: 7,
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
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EditProduk(item: item),
                              ),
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
      drawer: const CustomDrawer(),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color.fromARGB(255, 0, 0, 0),
        shape: const CircleBorder(side: BorderSide.none),
        onPressed: () =>
            const MyPageController().navigateToTambahProduk(context),
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
    );
  }
}
