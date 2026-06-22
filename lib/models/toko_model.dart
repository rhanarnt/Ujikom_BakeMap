/// Model data yang mewakili informasi toko bahan kue.
class TokoModel {
  // ID unik toko bahan kue (dihasilkan otomatis oleh SQLite)
  int? id;
  
  // Nama toko bahan kue
  String namaToko;
  
  // Alamat lengkap lokasi toko
  String alamat;
  
  // Wilayah kecamatan tempat toko berada (digunakan untuk filter pencarian)
  String kecamatan;
  
  // Nomor telepon atau kontak toko
  String telepon;
  
  // Titik koordinat latitude (lintang) lokasi toko pada peta
  double latitude;
  
  // Titik koordinat longitude (bujur) lokasi toko pada peta
  double longitude;
  
  // Jalur file foto toko bahan kue (opsional)
  String? foto;
  
  // Deskripsi produk atau informasi detail toko (opsional)
  String? deskripsi;
  
  // Jarak toko dari posisi pengguna saat ini dalam satuan kilometer (dihitung dinamis, tidak disimpan di SQLite)
  double? distance;

  /// Konstruktor untuk menginisialisasi objek TokoModel.
  TokoModel({
    this.id,
    required this.namaToko,
    required this.alamat,
    required this.kecamatan,
    required this.telepon,
    required this.latitude,
    required this.longitude,
    this.foto,
    this.deskripsi,
    this.distance,
  });

  /// Mengonversi objek TokoModel menjadi Map untuk disimpan ke database SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama_toko': namaToko,
      'alamat': alamat,
      'kecamatan': kecamatan,
      'telepon': telepon,
      'latitude': latitude,
      'longitude': longitude,
      'foto': foto,
      'deskripsi': deskripsi,
    };
  }

  /// Membuat objek TokoModel baru dari data Map yang dibaca dari SQLite.
  factory TokoModel.fromMap(Map<String, dynamic> map) {
    return TokoModel(
      id: map['id'],
      namaToko: map['nama_toko'],
      alamat: map['alamat'],
      kecamatan: map['kecamatan'],
      telepon: map['telepon'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      foto: map['foto'],
      deskripsi: map['deskripsi'],
    );
  }
}
