import 'package:flutter/material.dart';
import '../models/toko_model.dart';
import '../models/favorit_model.dart';
import '../database/db_helper.dart';

class FavoritProvider with ChangeNotifier {
  List<TokoModel> _favoritToko = [];
  bool _isLoading = false;

  List<TokoModel> get favoritToko => _favoritToko;
  bool get isLoading => _isLoading;

  Future<void> fetchFavorit(int userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _favoritToko = await DatabaseHelper.instance.getFavoritByUser(userId);
    } catch (e) {
      print(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> isFavorit(int userId, int tokoId) async {
    return await DatabaseHelper.instance.isFavorit(userId, tokoId);
  }

  Future<void> toggleFavorit(int userId, TokoModel toko) async {
    final isFav = await isFavorit(userId, toko.id!);
    
    if (isFav) {
      await DatabaseHelper.instance.removeFavorit(userId, toko.id!);
      _favoritToko.removeWhere((t) => t.id == toko.id);
    } else {
      final favorit = FavoritModel(userId: userId, tokoId: toko.id!);
      await DatabaseHelper.instance.addFavorit(favorit);
      _favoritToko.add(toko);
    }
    notifyListeners();
  }
}
