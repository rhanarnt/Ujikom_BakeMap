import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../database/db_helper.dart';

class AuthProvider with ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  String _hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<void> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id');
    if (userId != null) {
      _currentUser = await DatabaseHelper.instance.getUserById(userId);
      notifyListeners();
    }
  }

  Future<String?> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = await DatabaseHelper.instance.getUserByEmail(email);
      if (user == null) {
        return 'Email tidak ditemukan';
      }

      final hashedPassword = _hashPassword(password);
      if (user.password != hashedPassword) {
        return 'Password salah';
      }

      _currentUser = user;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('user_id', user.id!);

      return null; // Login success
    } catch (e) {
      return e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> register(String nama, String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final existingUser = await DatabaseHelper.instance.getUserByEmail(email);
      if (existingUser != null) {
        return 'Email sudah terdaftar';
      }

      final hashedPassword = _hashPassword(password);
      final newUser = UserModel(
        nama: nama,
        email: email,
        password: hashedPassword,
      );

      await DatabaseHelper.instance.createUser(newUser);
      return null; // Register success
    } catch (e) {
      return e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    _currentUser = null;
    notifyListeners();
  }

  Future<String?> updateProfile({String? nama, String? email, String? foto}) async {
    if (_currentUser == null) return 'User tidak ditemukan';
    _isLoading = true;
    notifyListeners();

    try {
      if (email != null && email != _currentUser!.email) {
        final existing = await DatabaseHelper.instance.getUserByEmail(email);
        if (existing != null) return 'Email sudah digunakan';
      }

      _currentUser!.nama = nama ?? _currentUser!.nama;
      _currentUser!.email = email ?? _currentUser!.email;
      _currentUser!.foto = foto ?? _currentUser!.foto;

      await DatabaseHelper.instance.updateUser(_currentUser!);
      return null;
    } catch (e) {
      return e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> updatePassword(String oldPassword, String newPassword) async {
    if (_currentUser == null) return 'User tidak ditemukan';
    _isLoading = true;
    notifyListeners();

    try {
      final hashedOld = _hashPassword(oldPassword);
      if (_currentUser!.password != hashedOld) {
        return 'Password lama salah';
      }

      final hashedNew = _hashPassword(newPassword);
      _currentUser!.password = hashedNew;

      await DatabaseHelper.instance.updateUser(_currentUser!);
      return null;
    } catch (e) {
      return e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
