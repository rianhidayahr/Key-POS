import 'package:file_picker/file_picker.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:keypos/component/font_style.dart';
import 'package:keypos/controller/produk_controller.dart';

class EditProduk extends StatefulWidget {
  const EditProduk({
    super.key,
    required this.item,
  });

  final Produk item;

  @override
  State<EditProduk> createState() => _EditProdukState();
}

const List<String> list = <String>['Coffee', 'Non-Coffee', 'Snack'];

class _EditProdukState extends State<EditProduk> {
  String dropdownValue = list.first;
  PlatformFile? pickedFile;
  String? downloadUrl;
  final dbRef = FirebaseDatabase.instance.ref('produk');
  bool _isLoading = false;
  String idProduk = "";
  String imageUrl = "";
  String imageName = "";

  @override
  void initState() {
    super.initState();

    namaProduk.text = widget.item.nama;
    hargaProduk.text = widget.item.harga.toString();
    deskripsiProduk.text = widget.item.deskripsi;
    idProduk = widget.item.id;
    dropdownValue = widget.item.kategori;
    imageUrl = widget.item.imageUrl;
    imageName = widget.item.imageName;
  }

  Future selectFile() async {
    final result = await FilePicker.platform.pickFiles();
    if (result == null) return;

    pickedFile = result.files.first;
    setState(() {});
  }

  Future uploadFile() async {
    final path = pickedFile!.name;
    Uint8List fileBytes = pickedFile!.bytes!;

    final storageRef = FirebaseStorage.instance.ref('produk').child(path);

    try {
      await storageRef.putData(
          fileBytes,
          SettableMetadata(
            contentType: "image/jpeg",
          ));

      downloadUrl = await storageRef.getDownloadURL();
      setState(() {});
      print(downloadUrl);
    } catch (e) {
      print(e);
    }
  }

  TextEditingController namaProduk = TextEditingController();
  TextEditingController hargaProduk = TextEditingController();
  TextEditingController deskripsiProduk = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            title: const Text(
              "Edit Produk",
              style: CustomTextStyle.titleStyle,
            ),
            automaticallyImplyLeading: false,
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15.0,
                ),
                child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white),
                    onPressed: () {
                      setState(() {
                        _isLoading = true;
                      });

                      try {
                        FirebaseDatabase.instance
                            .ref("produk")
                            .child(idProduk)
                            .remove();

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                "Produk ${namaProduk.text} dengan ID $idProduk berhasil dihapus"),
                          ),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                "Produk ${namaProduk.text} dengan ID $idProduk gagal dihapus"),
                          ),
                        );
                      } finally {
                        setState(() {
                          _isLoading = false;
                        });
                        Navigator.pop(context);
                      }
                    },
                    child: const Text("Hapus Produk")),
              )
            ],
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
                      Column(
                        children: [
                          Container(
                            margin: const EdgeInsets.only(bottom: 15),
                            height: 250,
                            width: 250,
                            decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all()),
                            child: Center(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Image.network(imageUrl),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 40),
                      SizedBox(
                        width: 250,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Kategori",
                              style: CustomTextStyle.paragraphStyle,
                            ),
                            DropdownButton(
                              dropdownColor: Colors.white,
                              value: dropdownValue,
                              items: list.map<DropdownMenuItem<String>>(
                                  (String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  dropdownValue = value!;
                                });
                              },
                              style: const TextStyle(
                                color: Colors.black,
                              ),
                            ),
                            const Text(
                              "Nama Produk",
                              style: CustomTextStyle.paragraphStyle,
                            ),
                            Container(
                              decoration: BoxDecoration(
                                  color:
                                      const Color.fromARGB(255, 255, 255, 255),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all()),
                              child: TextField(
                                controller: namaProduk,
                                decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.all(10)),
                              ),
                            ),
                            const Text(
                              "Harga Produk",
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
                                controller: hargaProduk,
                                inputFormatters: <TextInputFormatter>[
                                  FilteringTextInputFormatter.digitsOnly
                                ],
                                decoration: const InputDecoration(
                                    prefix: Text("Rp. "),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.all(10)),
                              ),
                            ),
                            const Text(
                              "Deskripsi",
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
                                controller: deskripsiProduk,
                                decoration: const InputDecoration(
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
                            await uploadFile();

                            Map<String, dynamic> produk = {
                              'nama': namaProduk.text.toString(),
                              'harga': int.parse(hargaProduk.text),
                              'kategori_produk': dropdownValue.toString(),
                              'deskripsi': deskripsiProduk.text.toString(),
                            };
                            await dbRef.child(idProduk).update(produk);

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    "Produk ${namaProduk.text} dengan ID $idProduk berhasil diubah"),
                              ),
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content:
                                    Text("{Produk gagal diubah, error: $e}"),
                              ),
                            );
                          } finally {
                            setState(() {
                              _isLoading = false;
                            });
                            Navigator.of(context).pop();
                          }
                        },
                        child: const Padding(
                          padding: EdgeInsets.all(10.0),
                          child: Text(
                            "Ubah",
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
