/// Model data yang mewakili informasi pengguna (user) di dalam aplikasi.
class UserModel {
  // ID unik pengguna (dihasilkan otomatis oleh SQLite)
  int? id;
  
  // Nama lengkap pengguna
  String nama;
  
  // Alamat email pengguna (digunakan untuk login)
  String email;
  
  // Kata sandi pengguna yang telah di-hash
  String password;
  
  // Jalur file foto profil pengguna (opsional)
  String? foto;

  /// Konstruktor untuk menginisialisasi objek UserModel.
  UserModel({
    this.id,
    required this.nama,
    required this.email,
    required this.password,
    this.foto,
  });

  /// Mengonversi objek UserModel menjadi Map untuk disimpan ke dalam database SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'email': email,
      'password': password,
      'foto': foto,
    };
  }

  /// Membuat objek UserModel baru dari data Map yang dibaca dari SQLite.
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      nama: map['nama'],
      email: map['email'],
      password: map['password'],
      foto: map['foto'],
    );
  }
}
