import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/toko_model.dart';
import '../database/db_helper.dart';
import '../services/location_service.dart';

/// Provider untuk mengelola dan memfilter data toko bahan kue beserta jarak lokasinya.
class TokoProvider with ChangeNotifier {
  // Menyimpan daftar seluruh toko bahan kue dari database
  List<TokoModel> _allToko = [];
  
  // Menyimpan daftar toko setelah difilter berdasarkan kata kunci pencarian atau kecamatan
  List<TokoModel> _filteredToko = [];
  
  // Status pemuatan data atau status penentuan lokasi GPS
  bool _isLoading = false;
  
  // Koordinat lokasi GPS pengguna saat ini
  Position? _currentPosition;

  // Getter untuk mengambil daftar toko terfilter
  List<TokoModel> get tokoList => _filteredToko;
  
  // Getter untuk status loading
  bool get isLoading => _isLoading;
  
  // Getter untuk mengambil koordinat lokasi pengguna saat ini
  Position? get currentPosition => _currentPosition;

  /// Mengambil data toko bahan kue dari database dengan filter kata kunci pencarian dan kecamatan.
  Future<void> fetchToko({String keyword = '', String? kecamatan}) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Mengambil data toko dari DatabaseHelper
      _allToko = await DatabaseHelper.instance.searchToko(keyword, kecamatan);
      
      // Menghitung jarak ke masing-masing toko jika lokasi sudah tersedia
      await _calculateDistances();
      _filteredToko = _allToko;
    } catch (e) {
      debugPrint('Error mengambil data toko: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Meminta izin lokasi dan mengambil koordinat GPS pengguna saat ini.
  Future<void> getUserLocation() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Mendapatkan posisi GPS saat ini melalui LocationService
      _currentPosition = await LocationService.getCurrentPosition();
      if (_allToko.isNotEmpty) {
        // Menghitung ulang jarak ke masing-masing toko jika data toko sudah dimuat
        await _calculateDistances();
      }
    } catch (e) {
      debugPrint('Error mendapatkan lokasi pengguna: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Menghitung jarak geometris dari lokasi pengguna ke setiap toko dan mengurutkannya dari terdekat.
  Future<void> _calculateDistances() async {
    if (_currentPosition == null) return;

    for (var toko in _allToko) {
      // Menghitung jarak dalam meter menggunakan koordinat lintang/bujur
      final distanceInMeters = LocationService.calculateDistance(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        toko.latitude,
        toko.longitude,
      );
      // Mengonversi meter ke kilometer
      toko.distance = distanceInMeters / 1000;
    }

    // Mengurutkan toko berdasarkan jarak terdekat
    _allToko.sort((a, b) => (a.distance ?? double.infinity).compareTo(b.distance ?? double.infinity));
  }

  /// Mengambil 5 rekomendasi toko bahan kue terdekat.
  List<TokoModel> getRecommendedToko() {
    if (_allToko.isEmpty) return [];
    
    // Mengembalikan 5 toko teratas yang paling dekat
    return _allToko.take(5).toList();
  }

  /// Mengambil daftar nama kecamatan unik untuk dropdown filter pencarian.
  List<String> getKecamatanList() {
    final Set<String> kecamatanSet = {};
    for (var toko in _allToko) {
      kecamatanSet.add(toko.kecamatan);
    }
    // Mengubah set ke list dan mengurutkannya secara alfabetis
    return kecamatanSet.toList()..sort();
  }
}
