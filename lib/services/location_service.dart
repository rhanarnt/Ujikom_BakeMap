import 'package:geolocator/geolocator.dart';

/// Layanan untuk mengelola izin GPS, mendeteksi koordinat lokasi pengguna saat ini, dan menghitung jarak.
class LocationService {
  
  /// Memeriksa status layanan lokasi (GPS) dan menangani permintaan izin lokasi pengguna.
  static Future<bool> handleLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Memeriksa apakah layanan GPS aktif di perangkat
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false; // Layanan lokasi dinonaktifkan
    }

    // Memeriksa status izin akses lokasi aplikasi
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      // Meminta izin akses lokasi jika belum pernah diizinkan
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false; // Izin lokasi ditolak oleh pengguna
      }
    }

    // Memeriksa jika izin lokasi ditolak secara permanen
    if (permission == LocationPermission.deniedForever) {
      return false; // Izin lokasi ditolak selamanya
    }

    return true; // Izin lokasi berhasil diberikan
  }

  /// Mengambil koordinat lokasi GPS pengguna saat ini dengan tingkat akurasi tinggi.
  static Future<Position?> getCurrentPosition() async {
    // Memeriksa izin lokasi terlebih dahulu
    final hasPermission = await handleLocationPermission();
    if (!hasPermission) return null;

    // Mengambil posisi saat ini
    return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
  }

  /// Menghitung jarak lurus (meter) antara dua koordinat geografis (lintang & bujur).
  static double calculateDistance(double startLatitude, double startLongitude,
      double endLatitude, double endLongitude) {
    return Geolocator.distanceBetween(
        startLatitude, startLongitude, endLatitude, endLongitude);
  }
}
