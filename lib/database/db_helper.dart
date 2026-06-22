import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_model.dart';
import '../models/toko_model.dart';
import '../models/favorit_model.dart';

/// Helper class untuk mengelola database SQLite aplikasi (inisialisasi, pembuatan tabel, seeding, dan CRUD).
class DatabaseHelper {
  // Instansi singleton dari DatabaseHelper
  static final DatabaseHelper instance = DatabaseHelper._init();
  
  // Objek database SQLite internal
  static Database? _database;

  // Konstruktor privat untuk memastikan instansi database bersifat tunggal (singleton)
  DatabaseHelper._init();

  // Getter asinkron untuk mendapatkan instansi database yang aktif
  Future<Database> get database async {
    if (_database != null) return _database!;
    // Menginisialisasi database jika belum pernah dibuat
    _database = await _initDB('bakemap_jember_v2.db');
    return _database!;
  }

  /// Membuka file database SQLite di direktori penyimpanan lokal perangkat.
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  /// Membuat tabel-tabel utama (users, toko, favorit) saat database pertama kali dibuat.
  Future _createDB(Database db, int version) async {
    // Membuat tabel 'users' untuk data pengguna
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        foto TEXT
      )
    ''');

    // Membuat tabel 'toko' untuk informasi toko bahan kue
    await db.execute('''
      CREATE TABLE toko (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_toko TEXT NOT NULL,
        alamat TEXT NOT NULL,
        kecamatan TEXT NOT NULL,
        telepon TEXT,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        foto TEXT,
        deskripsi TEXT
      )
    ''');

    // Membuat tabel relasi 'favorit' dengan constraint Foreign Key
    await db.execute('''
      CREATE TABLE favorit (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        toko_id INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
        FOREIGN KEY (toko_id) REFERENCES toko (id) ON DELETE CASCADE
      )
    ''');

    // Mengisi database awal dengan daftar toko bahan kue default (seeding)
    await _seedToko(db);
  }

  /// Mengisi data awal (seeding) toko-toko bahan kue di Jember ke dalam tabel toko dengan data asli.
  Future _seedToko(Database db) async {
    final List<Map<String, dynamic>> initialToko = [
      {
        'nama_toko': 'HMS (Toko Bahan Kue)',
        'alamat': 'Jl. KH Achmad Dahlan, Kebondalem, Kepatihan',
        'kecamatan': 'Kaliwates',
        'telepon': '081234567890',
        'latitude': -8.1689,
        'longitude': 113.7022,
        'deskripsi': 'Menyediakan aneka bahan, peralatan, hingga dekorasi kue lengkap dengan harga bersaing.'
      },
      {
        'nama_toko': 'Jecho Tobaku',
        'alamat': 'Jl. Kenanga No. 6, Jember Kidul',
        'kecamatan': 'Kaliwates',
        'telepon': '081234567891',
        'latitude': -8.1748,
        'longitude': 113.6965,
        'deskripsi': 'Menyediakan berbagai bahan, peralatan kue, hingga kebutuhan kemasan seperti plastik, mika, dan dus.'
      },
      {
        'nama_toko': 'Toko Alat & Bahan Kue Vanilla',
        'alamat': 'Jl. Sultan Agung, Kepatihan',
        'kecamatan': 'Kaliwates',
        'telepon': '081234567892',
        'latitude': -8.1703149,
        'longitude': 113.6980337,
        'deskripsi': 'Toko alat dan bahan kue strategis di pusat kota Jember dekat Alun-alun.'
      },
      {
        'nama_toko': 'Mocca (Toko Bahan Kue)',
        'alamat': 'Jl. Gajah Mada No. 148, Kaliwates',
        'kecamatan': 'Kaliwates',
        'telepon': '081234567893',
        'latitude': -8.1763095,
        'longitude': 113.6832967,
        'deskripsi': 'Salah satu pusat perbelanjaan bahan kue dan dekorasi terlengkap di Jember.'
      },
      {
        'nama_toko': 'Tobaku Moka',
        'alamat': 'Jl. Basuki Rahmat No. 59, Sumbersari',
        'kecamatan': 'Sumbersari',
        'telepon': '081234567894',
        'latitude': -8.1963665,
        'longitude': 113.7001605,
        'deskripsi': 'Menyediakan berbagai macam bahan kue, loyang, cetakan, dan hiasan kue.'
      },
      {
        'nama_toko': 'Tristar Plastik & Bahan Kue',
        'alamat': 'Jl. PB Sudirman No. 18, Jemberlor',
        'kecamatan': 'Patrang',
        'telepon': '081234567895',
        'latitude': -8.1610,
        'longitude': 113.7040,
        'deskripsi': 'Menyediakan plastik kemasan, dus kue, cup, dan beraneka bahan pembuat roti.'
      },
      {
        'nama_toko': 'LaRisso Supermarket (Section Tobaku)',
        'alamat': 'Jl. KH Shiddiq No. 43, Kaliwates',
        'kecamatan': 'Kaliwates',
        'telepon': '081234567896',
        'latitude': -8.1812,
        'longitude': 113.6978,
        'deskripsi': 'Supermarket modern dengan area khusus bahan kue yang cukup lengkap.'
      },
      {
        'nama_toko': 'Istana Kue Jember',
        'alamat': 'Jl. Sultan Agung No. 160, Kaliwates',
        'kecamatan': 'Kaliwates',
        'telepon': '081234567897',
        'latitude': -8.1712,
        'longitude': 113.6948,
        'deskripsi': 'Menyediakan aneka bahan kue, tepung, pengembang, perasa, serta cetakan kue terlengkap.'
      },
    ];

    for (var toko in initialToko) {
      await db.insert('toko', toko);
    }
  }

  // --- Operasi CRUD Pengguna (Users) ---
  
  /// Membuat baris data pengguna baru di database.
  Future<UserModel> createUser(UserModel user) async {
    final db = await instance.database;
    final id = await db.insert('users', user.toMap());
    user.id = id;
    return user;
  }

  /// Mencari data pengguna berdasarkan alamat email.
  Future<UserModel?> getUserByEmail(String email) async {
    final db = await instance.database;
    final maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );

    if (maps.isNotEmpty) {
      return UserModel.fromMap(maps.first);
    } else {
      return null;
    }
  }

  /// Mendapatkan detail informasi pengguna berdasarkan ID unik.
  Future<UserModel?> getUserById(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return UserModel.fromMap(maps.first);
    } else {
      return null;
    }
  }

  /// Memperbarui informasi profil atau password pengguna di tabel SQLite.
  Future<int> updateUser(UserModel user) async {
    final db = await instance.database;
    return db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  // --- Operasi CRUD Toko ---
  
  /// Mengambil semua data toko bahan kue yang diurutkan secara alfabetis.
  Future<List<TokoModel>> getAllToko() async {
    final db = await instance.database;
    final orderBy = 'nama_toko ASC';
    final result = await db.query('toko', orderBy: orderBy);
    return result.map((json) => TokoModel.fromMap(json)).toList();
  }
  
  /// Mencari toko berdasarkan nama (keyword) dan/atau filter kecamatan tertentu.
  Future<List<TokoModel>> searchToko(String keyword, String? kecamatan) async {
    final db = await instance.database;
    String whereString = "nama_toko LIKE ?";
    List<dynamic> whereArguments = ['%$keyword%'];

    if (kecamatan != null && kecamatan.isNotEmpty) {
      whereString += " AND kecamatan = ?";
      whereArguments.add(kecamatan);
    }

    final result = await db.query('toko', where: whereString, whereArgs: whereArguments);
    return result.map((json) => TokoModel.fromMap(json)).toList();
  }

  // --- Operasi CRUD Favorit ---
  
  /// Menyimpan toko bahan kue ke dalam daftar favorit pengguna.
  Future<int> addFavorit(FavoritModel favorit) async {
    final db = await instance.database;
    return await db.insert('favorit', favorit.toMap());
  }

  /// Menghapus toko bahan kue dari daftar favorit pengguna.
  Future<int> removeFavorit(int userId, int tokoId) async {
    final db = await instance.database;
    return await db.delete(
      'favorit',
      where: 'user_id = ? AND toko_id = ?',
      whereArgs: [userId, tokoId],
    );
  }

  /// Memeriksa apakah relasi favorit antara pengguna dan toko sudah ada di database.
  Future<bool> isFavorit(int userId, int tokoId) async {
    final db = await instance.database;
    final result = await db.query(
      'favorit',
      where: 'user_id = ? AND toko_id = ?',
      whereArgs: [userId, tokoId],
    );
    return result.isNotEmpty;
  }

  /// Mengambil semua toko bahan kue yang difavoritkan oleh pengguna menggunakan perintah JOIN.
  Future<List<TokoModel>> getFavoritByUser(int userId) async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT t.* FROM toko t
      INNER JOIN favorit f ON t.id = f.toko_id
      WHERE f.user_id = ?
    ''', [userId]);
    return result.map((json) => TokoModel.fromMap(json)).toList();
  }

  /// Menutup koneksi database SQLite secara aman.
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
