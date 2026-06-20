class TokoModel {
  int? id;
  String namaToko;
  String alamat;
  String kecamatan;
  String telepon;
  double latitude;
  double longitude;
  String? foto;
  String? deskripsi;
  double? distance; // Untuk sorting berdasarkan jarak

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
