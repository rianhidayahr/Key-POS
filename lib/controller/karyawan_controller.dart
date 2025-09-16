class KaryawanController {
  String key;
  String nama;
  String jabatan;
  String waktuLogin;

  KaryawanController({
    required this.key,
    required this.nama,
    required this.jabatan,
    required this.waktuLogin,
  });

  Map<String, dynamic> toMap() {
    return {
      'key': key,
      'nama': nama,
      'jabatan': jabatan,
      'waktuLogin': waktuLogin,
    };
  }

  factory KaryawanController.fromMap(String key, Map<dynamic, dynamic> map) {
    return KaryawanController(
      key: key,
      nama: map['username'] ?? '',
      jabatan: map['jabatan'] ?? '',
      waktuLogin: map['timestamp'] ?? '',
    );
  }
}
