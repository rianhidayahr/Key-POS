class InventarisController {
  String key;
  String id;
  String nama;
  String kategori;
  int stok;

  InventarisController({
    required this.key,
    required this.id,
    required this.nama,
    required this.kategori,
    required this.stok,
  });

  Map<String, dynamic> toMap() {
    return {
      'key': key,
      'id': id,
      'nama': nama,
      'kategori': kategori,
      'stok': stok,
    };
  }

  factory InventarisController.fromMap(String key, Map<dynamic, dynamic> map) {
    return InventarisController(
      key: key,
      id: map['id_inventaris'] ?? '',
      nama: map['nama'] ?? '',
      kategori: map['kategori'] ?? '',
      stok: map['stok'] ?? '',
    );
  }
}
