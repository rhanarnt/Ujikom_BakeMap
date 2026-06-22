import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/toko_provider.dart';
import '../toko/detail_toko_screen.dart';

/// Halaman untuk menampilkan rekomendasi toko bahan kue terdekat berdasarkan lokasi GPS pengguna.
class RekomendasiScreen extends StatelessWidget {
  const RekomendasiScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F0),
      appBar: AppBar(
        title: const Text(
          'Rekomendasi Terdekat',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF3E2723)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<TokoProvider>(
        builder: (context, provider, child) {
          // Menampilkan indikator loading saat memproses lokasi atau data toko
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3E2723)),
              ),
            );
          }

          // Menampilkan layar peringatan jika lokasi pengguna belum diizinkan atau tidak ditemukan
          if (provider.currentPosition == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.location_off_rounded,
                      size: 72,
                      color: Color(0xFF8D7E71),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Lokasi Tidak Diketahui',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF3E2723),
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Izinkan akses lokasi atau aktifkan GPS Anda agar kami dapat mencarikan toko bahan kue terdekat.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF8D7E71),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3E2723),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        // Memanggil fungsi provider untuk mendapatkan lokasi pengguna
                        provider.getUserLocation();
                      },
                      icon: const Icon(Icons.my_location_rounded, size: 18),
                      label: const Text(
                        'Cari Lokasi Saya',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // Mendapatkan daftar toko terdekat yang diurutkan berdasarkan jarak
          final rekomendasi = provider.getRecommendedToko();

          // Menampilkan layar kosong jika tidak ada toko dalam jangkauan terdekat
          if (rekomendasi.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(
                    Icons.storefront_rounded,
                    size: 72,
                    color: Color(0xFF8D7E71),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Tidak ada toko terdekat',
                    style: TextStyle(
                      color: Color(0xFF3E2723),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Semua toko berada terlalu jauh dari posisi Anda',
                    style: TextStyle(color: Color(0xFF8D7E71), fontSize: 13),
                  ),
                ],
              ),
            );
          }

          // Menampilkan daftar rekomendasi toko dalam bentuk kartu-kartu minimalis premium
          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            itemCount: rekomendasi.length,
            itemBuilder: (context, index) {
              final toko = rekomendasi[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF3E2723).withOpacity(0.03),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      // Berpindah ke halaman detail toko bahan kue saat kartu ditekan
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailTokoScreen(toko: toko),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Bagian foto toko berbentuk persegi bersudut melengkung
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: toko.foto != null
                                ? Image.file(
                                    File(toko.foto!),
                                    width: 84,
                                    height: 84,
                                    fit: BoxFit.cover,
                                  )
                                : Container(
                                    width: 84,
                                    height: 84,
                                    color: const Color(0xFFF3EDE4),
                                    child: const Icon(
                                      Icons.store_outlined,
                                      color: Color(0xFF8D7E71),
                                      size: 36,
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 16),
                          
                          // Informasi detail toko (Nama, Kecamatan, Alamat, Jarak)
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  toko.namaToko,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF3E2723),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on_outlined,
                                      size: 14,
                                      color: Color(0xFF8D7E71),
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        toko.kecamatan,
                                        style: const TextStyle(
                                          color: Color(0xFF8D7E71), 
                                          fontSize: 13, 
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  toko.alamat,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12, 
                                    color: Color(0xFF5D4E43), 
                                    height: 1.3,
                                  ),
                                ),
                                // Menampilkan chip penunjuk jarak jika data jarak tersedia
                                if (toko.distance != null) ...[
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFD4A373).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${toko.distance!.toStringAsFixed(2)} km terdekat',
                                      style: const TextStyle(
                                        color: Color(0xFF3E2723),
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ]
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
