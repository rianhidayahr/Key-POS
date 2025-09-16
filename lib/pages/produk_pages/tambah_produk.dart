import 'package:file_picker/file_picker.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:keypos/component/font_style.dart';

class TambahProduk extends StatefulWidget {
  const TambahProduk({super.key});

  @override
  State<TambahProduk> createState() => _TambahProdukState();
}

const List<String> list = <String>['Coffee', 'Non-Coffee', 'Snack'];

class _TambahProdukState extends State<TambahProduk> {
  String dropdownValue = list.first;
  PlatformFile? pickedFile;
  String? downloadUrl;
  final dbRef = FirebaseDatabase.instance.ref('produk');
  String newId = "P000";
  bool _isLoading = false;

  Future produkIdMaker() async {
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
        newId = 'P${newIdNumber.toString().padLeft(3, '0')}';
        setState(() {});
      }
    } catch (e) {
      print(e);
    }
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
                      Column(
                        children: [
                          if (pickedFile == null)
                            InkWell(
                              onTap: () async {
                                selectFile();
                              },
                              child: Container(
                                height: 250,
                                width: 250,
                                decoration: BoxDecoration(
                                    color: Colors.grey,
                                    borderRadius: BorderRadius.circular(20)),
                                child: const Center(
                                  child: Text(
                                    "Upload Gambar",
                                    style: CustomTextStyle.drawerNameStyle,
                                  ),
                                ),
                              ),
                            ),
                          if (pickedFile != null)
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
                                      child: Image.memory(
                                        fit: BoxFit.fill,
                                        pickedFile!.bytes!,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 40),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                      elevation: 0,
                                      backgroundColor: Colors.black,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10))),
                                  onPressed: () {
                                    selectFile();
                                  },
                                  child: const Text(
                                    "Upload Ulang Gambar",
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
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
                            await produkIdMaker();
                            Map<String, dynamic> produkBaru = {
                              'id_produk': newId,
                              'nama': namaProduk.text.toString(),
                              'harga': int.parse(hargaProduk.text),
                              'kategori_produk': dropdownValue.toString(),
                              'deskripsi': deskripsiProduk.text.toString(),
                              'imageUrl': downloadUrl.toString(),
                              'imageName': pickedFile!.name,
                            };
                            await dbRef.child(newId).set(produkBaru);

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    "Produk ${namaProduk.text} dengan ID $newId berhasil ditambahkan"),
                              ),
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    "{Produk gagal ditambahkan, error: $e}"),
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
