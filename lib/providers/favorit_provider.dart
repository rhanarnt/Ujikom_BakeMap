import 'package:flutter/material.dart';
import '../models/toko_model.dart';
import '../models/favorit_model.dart';
import '../database/db_helper.dart';

/// Provider untuk mengelola status dan data toko bahan kue favorit pengguna.
class FavoritProvider with ChangeNotifier {
  // Daftar toko bahan kue yang difavoritkan oleh pengguna
  List<TokoModel> _favoritToko = [];
  
  // Status loading saat memuat data favorit dari database
  bool _isLoading = false;

  // Getter untuk mengambil daftar toko favorit
  List<TokoModel> get favoritToko => _favoritToko;
  
  // Getter untuk mengambil status loading
  bool get isLoading => _isLoading;

  /// Mengambil daftar toko favorit berdasarkan ID pengguna dari database.
  Future<void> fetchFavorit(int userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Membaca data toko favorit dari DatabaseHelper
      _favoritToko = await DatabaseHelper.instance.getFavoritByUser(userId);
    } catch (e) {
      debugPrint('Error mengambil data favorit: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Memeriksa apakah suatu toko telah ditandai sebagai favorit oleh pengguna.
  Future<bool> isFavorit(int userId, int tokoId) async {
    return await DatabaseHelper.instance.isFavorit(userId, tokoId);
  }

  /// Menambah atau menghapus toko dari daftar favorit pengguna secara dinamis.
  Future<void> toggleFavorit(int userId, TokoModel toko) async {
    final isFav = await isFavorit(userId, toko.id!);
    
    if (isFav) {
      // Jika sudah favorit, hapus dari database dan list lokal
      await DatabaseHelper.instance.removeFavorit(userId, toko.id!);
      _favoritToko.removeWhere((t) => t.id == toko.id);
    } else {
      // Jika belum favorit, tambahkan ke database dan list lokal
      final favorit = FavoritModel(userId: userId, tokoId: toko.id!);
      await DatabaseHelper.instance.addFavorit(favorit);
      _favoritToko.add(toko);
    }
    notifyListeners();
  }
}
