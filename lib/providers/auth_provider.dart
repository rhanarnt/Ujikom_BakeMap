import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../database/db_helper.dart';

/// Provider untuk mengelola status autentikasi, registrasi, sesi login, profil, dan sandi pengguna.
class AuthProvider with ChangeNotifier {
  // Menyimpan data model pengguna yang sedang login saat ini
  UserModel? _currentUser;
  
  // Status loading untuk aktivitas autentikasi
  bool _isLoading = false;

  // Getter untuk mengambil data pengguna yang sedang login
  UserModel? get currentUser => _currentUser;
  
  // Getter untuk status loading
  bool get isLoading => _isLoading;

  /// Melakukan hashing password teks biasa menjadi SHA-256 untuk keamanan penyimpanan.
  String _hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Memeriksa apakah ada sesi login pengguna yang tersimpan di SharedPreferences saat aplikasi dibuka.
  Future<void> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id');
    if (userId != null) {
      // Mengambil data pengguna dari database berdasarkan ID yang tersimpan
      _currentUser = await DatabaseHelper.instance.getUserById(userId);
      notifyListeners();
    }
  }

  /// Melakukan validasi kredensial login (email & password) dan menyimpan sesi login jika berhasil.
  Future<String?> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Mencari pengguna berdasarkan email di database
      final user = await DatabaseHelper.instance.getUserByEmail(email);
      if (user == null) {
        return 'Email tidak ditemukan';
      }

      // Memeriksa kecocokan kata sandi yang di-hash
      final hashedPassword = _hashPassword(password);
      if (user.password != hashedPassword) {
        return 'Password salah';
      }

      // Menyimpan informasi user di state provider dan SharedPreferences
      _currentUser = user;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('user_id', user.id!);

      return null; // Login berhasil
    } catch (e) {
      return e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mendaftarkan akun pengguna baru ke database jika alamat email belum terdaftar sebelumnya.
  Future<String?> register(String nama, String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Memeriksa apakah email sudah pernah didaftarkan
      final existingUser = await DatabaseHelper.instance.getUserByEmail(email);
      if (existingUser != null) {
        return 'Email sudah terdaftar';
      }

      // Membuat objek pengguna baru dengan password yang telah di-hash
      final hashedPassword = _hashPassword(password);
      final newUser = UserModel(
        nama: nama,
        email: email,
        password: hashedPassword,
      );

      // Menyimpan pengguna baru ke dalam database
      await DatabaseHelper.instance.createUser(newUser);
      return null; // Registrasi berhasil
    } catch (e) {
      return e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Keluar dari sesi login saat ini dengan menghapus data sesi di SharedPreferences dan mengosongkan state user.
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    _currentUser = null;
    notifyListeners();
  }

  /// Memperbarui informasi profil dasar pengguna (Nama, Email, dan Foto Profil) di database.
  Future<String?> updateProfile({String? nama, String? email, String? foto}) async {
    if (_currentUser == null) return 'User tidak ditemukan';
    _isLoading = true;
    notifyListeners();

    try {
      // Memeriksa kepemilikan email baru jika email diubah
      if (email != null && email != _currentUser!.email) {
        final existing = await DatabaseHelper.instance.getUserByEmail(email);
        if (existing != null) return 'Email sudah digunakan';
      }

      // Memperbarui atribut lokal di objek pengguna
      _currentUser!.nama = nama ?? _currentUser!.nama;
      _currentUser!.email = email ?? _currentUser!.email;
      _currentUser!.foto = foto ?? _currentUser!.foto;

      // Menyimpan data yang diperbarui ke database
      await DatabaseHelper.instance.updateUser(_currentUser!);
      return null;
    } catch (e) {
      return e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Memperbarui password pengguna setelah memvalidasi kecocokan password lama.
  Future<String?> updatePassword(String oldPassword, String newPassword) async {
    if (_currentUser == null) return 'User tidak ditemukan';
    _isLoading = true;
    notifyListeners();

    try {
      // Memeriksa kecocokan password lama
      final hashedOld = _hashPassword(oldPassword);
      if (_currentUser!.password != hashedOld) {
        return 'Password lama salah';
      }

      // Menyimpan password baru yang telah di-hash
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
