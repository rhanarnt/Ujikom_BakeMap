import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/toko_provider.dart';
import '../toko/detail_toko_screen.dart';

class RekomendasiScreen extends StatelessWidget {
  const RekomendasiScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rekomendasi Terdekat'),
      ),
      body: Consumer<TokoProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.currentPosition == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.location_off, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('Lokasi tidak diketahui'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      provider.getUserLocation();
                    },
                    child: const Text('Cari Lokasi Saya'),
                  )
                ],
              ),
            );
          }

          final rekomendasi = provider.getRecommendedToko();

          if (rekomendasi.isEmpty) {
            return const Center(child: Text('Tidak ada toko terdekat'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: rekomendasi.length,
            itemBuilder: (context, index) {
              final toko = rekomendasi[index];
              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: toko.foto != null
                        ? Image.file(
                            File(toko.foto!),
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: 60,
                            height: 60,
                            color: Colors.brown[100],
                            child: const Icon(Icons.store, color: Colors.brown),
                          ),
                  ),
                  title: Text(
                    toko.namaToko,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(toko.alamat, maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '${toko.distance?.toStringAsFixed(2) ?? '-'} km',
                          style: TextStyle(
                            color: Colors.green[700],
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailTokoScreen(toko: toko),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
