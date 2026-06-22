import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../../providers/auth_provider.dart';

/// Halaman profil pengguna yang memungkinkan pembaruan nama, email, foto profil, dan kata sandi.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Key form untuk validasi input profil dasar
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  
  // Key form untuk validasi ubah password
  final _passwordFormKey = GlobalKey<FormState>();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  
  // Jalur file foto profil lokal
  String? _fotoPath;

  @override
  void initState() {
    super.initState();
    // Menginisialisasi input dengan data pengguna saat ini dari AuthProvider
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (user != null) {
      _namaController.text = user.nama;
      _emailController.text = user.email;
      _fotoPath = user.foto;
    }
  }

  @override
  void dispose() {
    // Membersihkan controller untuk mencegah kebocoran memori
    _namaController.dispose();
    _emailController.dispose();
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  /// Fungsi untuk memilih gambar dari galeri perangkat dan menyimpannya secara permanen.
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      try {
        // Menyimpan file gambar terpilih ke direktori dokumen aplikasi secara permanen
        final appDir = await getApplicationDocumentsDirectory();
        final fileName = pickedFile.name;
        final savedFile = await File(pickedFile.path).copy('${appDir.path}/$fileName');
        
        setState(() {
          _fotoPath = savedFile.path;
        });
      } catch (e) {
        debugPrint('Gagal menyimpan foto: $e');
        // Menggunakan jalur sementara jika penyalinan file gagal
        setState(() {
          _fotoPath = pickedFile.path;
        });
      }
    }
  }

  /// Fungsi untuk menyimpan perubahan data profil dasar (Nama, Email, dan Foto).
  void _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final error = await authProvider.updateProfile(
        nama: _namaController.text.trim(),
        email: _emailController.text.trim(),
        foto: _fotoPath,
      );

      if (error == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profil berhasil diperbarui'),
            backgroundColor: Color(0xFFD4A373),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  /// Menampilkan dialog ubah kata sandi dengan desain kustom yang minimalis.
  void _changePassword() {
    showDialog(
      context: context,
      builder: (context) {
        bool obscureOld = true;
        bool obscureNew = true;

        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: const Color(0xFFFAF6F0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: const Text(
                'Ubah Password',
                style: TextStyle(
                  color: Color(0xFF3E2723),
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Form(
                key: _passwordFormKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Kolom input password lama
                    TextFormField(
                      controller: _oldPasswordController,
                      obscureText: obscureOld,
                      style: const TextStyle(color: Color(0xFF2E2520), fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        labelText: 'Password Lama',
                        labelStyle: const TextStyle(color: Color(0xFF8D7E71)),
                        prefixIcon: const Icon(Icons.lock_outline_rounded, color: Color(0xFF8D7E71)),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscureOld ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                            color: const Color(0xFF8D7E71),
                          ),
                          onPressed: () => setStateDialog(() => obscureOld = !obscureOld),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: const Color(0xFF3E2723).withOpacity(0.06), width: 1.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: Color(0xFF3E2723), width: 2),
                        ),
                      ),
                      validator: (v) => v!.isEmpty ? 'Tidak boleh kosong' : null,
                    ),
                    const SizedBox(height: 16),
                    // Kolom input password baru
                    TextFormField(
                      controller: _newPasswordController,
                      obscureText: obscureNew,
                      style: const TextStyle(color: Color(0xFF2E2520), fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        labelText: 'Password Baru',
                        labelStyle: const TextStyle(color: Color(0xFF8D7E71)),
                        prefixIcon: const Icon(Icons.lock_rounded, color: Color(0xFF8D7E71)),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscureNew ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                            color: const Color(0xFF8D7E71),
                          ),
                          onPressed: () => setStateDialog(() => obscureNew = !obscureNew),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: const Color(0xFF3E2723).withOpacity(0.06), width: 1.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: Color(0xFF3E2723), width: 2),
                        ),
                      ),
                      validator: (v) {
                        if (v!.isEmpty) return 'Tidak boleh kosong';
                        if (v.length < 6) return 'Minimal 6 karakter';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              actionsPadding: const EdgeInsets.only(right: 16, bottom: 16, left: 16),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF8D7E71),
                  ),
                  child: const Text('Batal', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3E2723),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    if (_passwordFormKey.currentState!.validate()) {
                      final authProvider = Provider.of<AuthProvider>(context, listen: false);
                      final navigator = Navigator.of(context);
                      final scaffoldMessenger = ScaffoldMessenger.of(context);

                      final error = await authProvider.updatePassword(
                        _oldPasswordController.text,
                        _newPasswordController.text,
                      );

                      navigator.pop();

                      if (error == null) {
                        scaffoldMessenger.showSnackBar(
                          const SnackBar(
                            content: Text('Password berhasil diubah'),
                            backgroundColor: Color(0xFFD4A373),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        _oldPasswordController.clear();
                        _newPasswordController.clear();
                      } else {
                        scaffoldMessenger.showSnackBar(
                          SnackBar(
                            content: Text(error),
                            backgroundColor: Colors.redAccent,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    }
                  },
                  child: const Text('Simpan', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Membaca status loading saat pembaruan profil sedang berlangsung
    final isLoading = Provider.of<AuthProvider>(context).isLoading;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F0),
      appBar: AppBar(
        title: const Text(
          'Profil Saya',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF3E2723)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 12),
              // Area foto profil dengan tombol unggah yang mengambang
              GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFD4A373).withOpacity(0.4),
                          width: 4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF3E2723).withOpacity(0.06),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: const Color(0xFFF3EDE4),
                        backgroundImage: _fotoPath != null ? FileImage(File(_fotoPath!)) : null,
                        child: _fotoPath == null
                            ? const Icon(Icons.person_rounded, size: 64, color: Color(0xFF8D7E71))
                            : null,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 4,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3E2723),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.5),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF3E2723).withOpacity(0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 18),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),
              
              // Input Nama Lengkap
              TextFormField(
                controller: _namaController,
                style: const TextStyle(color: Color(0xFF2E2520), fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  labelText: 'Nama Lengkap',
                  labelStyle: const TextStyle(color: Color(0xFF8D7E71)),
                  prefixIcon: const Icon(Icons.person_outline_rounded, color: Color(0xFF8D7E71)),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: const Color(0xFF3E2723).withOpacity(0.06), width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFF3E2723), width: 2),
                  ),
                ),
                validator: (value) => value!.isEmpty ? 'Nama tidak boleh kosong' : null,
              ),
              const SizedBox(height: 18),
              
              // Input Alamat Email
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(color: Color(0xFF2E2520), fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  labelText: 'Email',
                  labelStyle: const TextStyle(color: Color(0xFF8D7E71)),
                  prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFF8D7E71)),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: const Color(0xFF3E2723).withOpacity(0.06), width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFF3E2723), width: 2),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Email tidak boleh kosong';
                  if (!value.contains('@')) return 'Format email tidak valid';
                  return null;
                },
              ),
              const SizedBox(height: 36),
              
              // Tombol Simpan Perubahan Profil
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    backgroundColor: const Color(0xFF3E2723),
                    foregroundColor: Colors.white,
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                        )
                      : const Text(
                          'Simpan Perubahan',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              
              // Tombol Ubah Password
              SizedBox(
                width: double.infinity,
                height: 54,
                child: OutlinedButton(
                  onPressed: _changePassword,
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    side: const BorderSide(color: Color(0xFF3E2723), width: 1.5),
                    foregroundColor: const Color(0xFF3E2723),
                  ),
                  child: const Text(
                    'Ubah Password',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
