class TransaksiController {
  String key;
  int totalHarga;
  int jumlahProduk;
  String metodePembayaran;
  String namaKasir;

  String tanggal;
  String waktu;
  List<Produk> produkList;

  TransaksiController({
    required this.key,
    required this.totalHarga,
    required this.jumlahProduk,
    required this.metodePembayaran,
    required this.namaKasir,
    required this.produkList,
    required this.tanggal,
    required this.waktu,
  });

  factory TransaksiController.fromMap(String key, Map<dynamic, dynamic> data) {
    List<Produk> produkList = [];
    if (data['produk'] != null) {
      data['produk'].forEach((item) {
        produkList.add(Produk.fromMap(item));
      });
    }
    return TransaksiController(
      key: key,
      totalHarga: data['total_harga'] ?? 0,
      jumlahProduk: data['jumlah_produk'] ?? 0,
      metodePembayaran: data['metode_pembayaran'] ?? '',
      namaKasir: data['nama_kasir'] ?? '',
      produkList: produkList,
      tanggal: data['tanggal'] ?? '',
      waktu: data['waktu'] ?? '',
    );
  }
}

class Produk {
  String namaProduk;
  int hargaProduk;
  int jumlahProduk;
  String keterangan;

  Produk({
    required this.namaProduk,
    required this.hargaProduk,
    required this.jumlahProduk,
    required this.keterangan,
  });

  factory Produk.fromMap(Map<dynamic, dynamic> data) {
    return Produk(
      namaProduk: data['nama_produk'] ?? '',
      hargaProduk: data['harga_produk'] ?? 0,
      jumlahProduk: data['jumlah_produk'] ?? 0,
      keterangan: data['keterangan'] ?? '',
    );
  }
}
