import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/toko_model.dart';
import '../database/db_helper.dart';
import '../services/location_service.dart';

class TokoProvider with ChangeNotifier {
  List<TokoModel> _allToko = [];
  List<TokoModel> _filteredToko = [];
  bool _isLoading = false;
  Position? _currentPosition;

  List<TokoModel> get tokoList => _filteredToko;
  bool get isLoading => _isLoading;
  Position? get currentPosition => _currentPosition;

  Future<void> fetchToko({String keyword = '', String? kecamatan}) async {
    _isLoading = true;
    notifyListeners();

    try {
      _allToko = await DatabaseHelper.instance.searchToko(keyword, kecamatan);
      await _calculateDistances();
      _filteredToko = _allToko;
    } catch (e) {
      print(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> getUserLocation() async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentPosition = await LocationService.getCurrentPosition();
      if (_allToko.isNotEmpty) {
        await _calculateDistances();
      }
    } catch (e) {
      print(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _calculateDistances() async {
    if (_currentPosition == null) return;

    for (var toko in _allToko) {
      final distanceInMeters = LocationService.calculateDistance(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        toko.latitude,
        toko.longitude,
      );
      toko.distance = distanceInMeters / 1000; // Convert to kilometers
    }

    _allToko.sort((a, b) => (a.distance ?? double.infinity).compareTo(b.distance ?? double.infinity));
  }

  List<TokoModel> getRecommendedToko() {
    if (_allToko.isEmpty) return [];
    
    // Asumsi toko sudah disort berdasarkan jarak di _calculateDistances()
    return _allToko.take(5).toList();
  }

  List<String> getKecamatanList() {
    final Set<String> kecamatanSet = {};
    for (var toko in _allToko) {
      kecamatanSet.add(toko.kecamatan);
    }
    return kecamatanSet.toList()..sort();
  }
}
