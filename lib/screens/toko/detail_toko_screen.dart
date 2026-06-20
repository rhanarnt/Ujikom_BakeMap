import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/toko_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorit_provider.dart';
import '../maps/maps_screen.dart';

class DetailTokoScreen extends StatefulWidget {
  final TokoModel toko;

  const DetailTokoScreen({Key? key, required this.toko}) : super(key: key);

  @override
  State<DetailTokoScreen> createState() => _DetailTokoScreenState();
}

class _DetailTokoScreenState extends State<DetailTokoScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
      if (user != null) {
        Provider.of<FavoritProvider>(context, listen: false).fetchFavorit(user.id!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).currentUser;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Toko'),
        actions: [
          if (user != null)
            Consumer<FavoritProvider>(
              builder: (context, favProvider, child) {
                final isFav = favProvider.favoritToko.any((t) => t.id == widget.toko.id);
                return IconButton(
                  icon: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? Colors.red : null,
                  ),
                  onPressed: () {
                    favProvider.toggleFavorit(user.id!, widget.toko);
                  },
                );
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image Header
            Container(
              height: 250,
              color: Colors.brown[100],
              child: widget.toko.foto != null
                  ? Image.file(
                      File(widget.toko.foto!),
                      fit: BoxFit.cover,
                    )
                  : const Icon(Icons.store, size: 100, color: Colors.brown),
            ),
            
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.toko.namaToko,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (widget.toko.distance != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.directions_run, size: 16, color: Colors.blue[700]),
                          const SizedBox(width: 4),
                          Text(
                            'Berjarak ${widget.toko.distance!.toStringAsFixed(2)} km dari lokasi Anda',
                            style: TextStyle(
                              color: Colors.blue[700],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  
                  const Divider(),
                  const SizedBox(height: 16),

                  _buildInfoRow(Icons.location_on, 'Alamat', widget.toko.alamat),
                  const SizedBox(height: 12),
                  _buildInfoRow(Icons.map, 'Kecamatan', widget.toko.kecamatan),
                  const SizedBox(height: 12),
                  _buildInfoRow(Icons.phone, 'Telepon', widget.toko.telepon),
                  
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),

                  const Text(
                    'Deskripsi',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.toko.deskripsi ?? 'Tidak ada deskripsi',
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.5,
                      color: Colors.black87,
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MapsScreen(targetToko: widget.toko),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        backgroundColor: Colors.brown,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.map),
                      label: const Text(
                        'Lihat di Peta',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.brown, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
