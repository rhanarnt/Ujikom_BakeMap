/// Model data yang mewakili hubungan relasi toko favorit yang disimpan oleh pengguna.
class FavoritModel {
  // ID unik favorit (dihasilkan otomatis oleh SQLite)
  int? id;
  
  // ID pengguna yang memfavoritkan toko (terhubung ke tabel user)
  int userId;
  
  // ID toko bahan kue yang difavoritkan (terhubung ke tabel toko)
  int tokoId;

  /// Konstruktor untuk menginisialisasi objek FavoritModel.
  FavoritModel({
    this.id,
    required this.userId,
    required this.tokoId,
  });

  /// Mengonversi objek FavoritModel menjadi Map untuk disimpan ke dalam database SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'toko_id': tokoId,
    };
  }

  /// Membuat objek FavoritModel baru dari data Map yang dibaca dari SQLite.
  factory FavoritModel.fromMap(Map<String, dynamic> map) {
    return FavoritModel(
      id: map['id'],
      userId: map['user_id'],
      tokoId: map['toko_id'],
    );
  }
}
