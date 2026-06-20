import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_model.dart';
import '../models/toko_model.dart';
import '../models/favorit_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('bakemap_jember.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        foto TEXT
      )
    ''');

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

    await db.execute('''
      CREATE TABLE favorit (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        toko_id INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
        FOREIGN KEY (toko_id) REFERENCES toko (id) ON DELETE CASCADE
      )
    ''');

    await _seedToko(db);
  }

  Future _seedToko(Database db) async {
    final List<Map<String, dynamic>> initialToko = [
      {
        'nama_toko': 'Inti Sari Bahan Kue',
        'alamat': 'Jl. Diponegoro No. 12',
        'kecamatan': 'Kaliwates',
        'telepon': '081234567890',
        'latitude': -8.1711,
        'longitude': 113.7022,
        'deskripsi': 'Menjual berbagai macam bahan kue lengkap dengan harga grosir.'
      },
      {
        'nama_toko': 'Mutiara Bahan Kue',
        'alamat': 'Jl. Gajah Mada No. 45',
        'kecamatan': 'Kaliwates',
        'telepon': '081234567891',
        'latitude': -8.1695,
        'longitude': 113.7011,
        'deskripsi': 'Spesialis bahan roti, cake, dan peralatan baking.'
      },
      {
        'nama_toko': 'Makmur Jaya',
        'alamat': 'Jl. Hayam Wuruk No. 8',
        'kecamatan': 'Kaliwates',
        'telepon': '081234567892',
        'latitude': -8.1730,
        'longitude': 113.6950,
        'deskripsi': 'Toko perlengkapan kue terlengkap di Jember.'
      },
      {
        'nama_toko': 'Harapan Jaya',
        'alamat': 'Jl. Trunojoyo No. 90',
        'kecamatan': 'Patrang',
        'telepon': '081234567893',
        'latitude': -8.1650,
        'longitude': 113.7000,
        'deskripsi': 'Bahan kue, plastik, dan dus roti.'
      },
      {
        'nama_toko': 'Sari Manis',
        'alamat': 'Jl. Kalimantan No. 3',
        'kecamatan': 'Sumbersari',
        'telepon': '081234567894',
        'latitude': -8.1666,
        'longitude': 113.7150,
        'deskripsi': 'Dekat dengan kampus, cocok untuk mahasiswa.'
      },
      {
        'nama_toko': 'Sempurna Toko Kue',
        'alamat': 'Jl. Riau No. 11',
        'kecamatan': 'Sumbersari',
        'telepon': '081234567895',
        'latitude': -8.1680,
        'longitude': 113.7120,
        'deskripsi': 'Bahan kue kualitas premium.'
      },
      {
        'nama_toko': 'Bintang Terang',
        'alamat': 'Jl. A. Yani No. 50',
        'kecamatan': 'Kaliwates',
        'telepon': '081234567896',
        'latitude': -8.1700,
        'longitude': 113.6900,
        'deskripsi': 'Supplier bahan kue terpercaya.'
      },
      {
        'nama_toko': 'Cemerlang Bahan Kue',
        'alamat': 'Jl. Letjen Soeprapto No. 22',
        'kecamatan': 'Sumbersari',
        'telepon': '081234567897',
        'latitude': -8.1600,
        'longitude': 113.7250,
        'deskripsi': 'Kebutuhan kue dan roti untuk cafe dan rumahan.'
      },
      {
        'nama_toko': 'Kencana',
        'alamat': 'Jl. Raya Rambipuji No. 1',
        'kecamatan': 'Rambipuji',
        'telepon': '081234567898',
        'latitude': -8.2100,
        'longitude': 113.6100,
        'deskripsi': 'Toko bahan kue terdekat di area Rambipuji.'
      },
      {
        'nama_toko': 'Sinar Makmur',
        'alamat': 'Jl. Raya Tanggul No. 44',
        'kecamatan': 'Tanggul',
        'telepon': '081234567899',
        'latitude': -8.1650,
        'longitude': 113.4500,
        'deskripsi': 'Pusat belanja bahan kue daerah Tanggul.'
      },
      {
        'nama_toko': 'Pilihan Bunda',
        'alamat': 'Jl. Raya Ambulu No. 80',
        'kecamatan': 'Ambulu',
        'telepon': '081234567800',
        'latitude': -8.3400,
        'longitude': 113.6200,
        'deskripsi': 'Bahan dan cetakan kue lengkap.'
      },
      {
        'nama_toko': 'Surya Kue',
        'alamat': 'Jl. Raya Puger No. 25',
        'kecamatan': 'Puger',
        'telepon': '081234567801',
        'latitude': -8.3700,
        'longitude': 113.4700,
        'deskripsi': 'Toko kue andalan masyarakat Puger.'
      },
      {
        'nama_toko': 'Rukun Jaya',
        'alamat': 'Jl. Raya Kencong No. 12',
        'kecamatan': 'Kencong',
        'telepon': '081234567802',
        'latitude': -8.2700,
        'longitude': 113.3600,
        'deskripsi': 'Tersedia mentega, tepung, cokelat dll.'
      },
      {
        'nama_toko': 'Maju Jaya',
        'alamat': 'Jl. Raya Balung No. 70',
        'kecamatan': 'Balung',
        'telepon': '081234567803',
        'latitude': -8.2700,
        'longitude': 113.5400,
        'deskripsi': 'Lengkap dan murah.'
      },
      {
        'nama_toko': 'Aneka Ragam',
        'alamat': 'Jl. Raya Wuluhan No. 15',
        'kecamatan': 'Wuluhan',
        'telepon': '081234567804',
        'latitude': -8.3500,
        'longitude': 113.5400,
        'deskripsi': 'Berbagai varian bahan kue dan packaging.'
      },
    ];

    for (var toko in initialToko) {
      await db.insert('toko', toko);
    }
  }

  // --- User CRUD ---
  Future<UserModel> createUser(UserModel user) async {
    final db = await instance.database;
    final id = await db.insert('users', user.toMap());
    user.id = id;
    return user;
  }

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

  Future<int> updateUser(UserModel user) async {
    final db = await instance.database;
    return db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  // --- Toko CRUD ---
  Future<List<TokoModel>> getAllToko() async {
    final db = await instance.database;
    final orderBy = 'nama_toko ASC';
    final result = await db.query('toko', orderBy: orderBy);
    return result.map((json) => TokoModel.fromMap(json)).toList();
  }
  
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

  // --- Favorit CRUD ---
  Future<int> addFavorit(FavoritModel favorit) async {
    final db = await instance.database;
    return await db.insert('favorit', favorit.toMap());
  }

  Future<int> removeFavorit(int userId, int tokoId) async {
    final db = await instance.database;
    return await db.delete(
      'favorit',
      where: 'user_id = ? AND toko_id = ?',
      whereArgs: [userId, tokoId],
    );
  }

  Future<bool> isFavorit(int userId, int tokoId) async {
    final db = await instance.database;
    final result = await db.query(
      'favorit',
      where: 'user_id = ? AND toko_id = ?',
      whereArgs: [userId, tokoId],
    );
    return result.isNotEmpty;
  }

  Future<List<TokoModel>> getFavoritByUser(int userId) async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT t.* FROM toko t
      INNER JOIN favorit f ON t.id = f.toko_id
      WHERE f.user_id = ?
    ''', [userId]);
    return result.map((json) => TokoModel.fromMap(json)).toList();
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
