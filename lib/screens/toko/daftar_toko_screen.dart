import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/toko_provider.dart';
import '../../models/toko_model.dart';
import 'detail_toko_screen.dart';

class DaftarTokoScreen extends StatefulWidget {
  const DaftarTokoScreen({Key? key}) : super(key: key);

  @override
  State<DaftarTokoScreen> createState() => _DaftarTokoScreenState();
}

class _DaftarTokoScreenState extends State<DaftarTokoScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedKecamatan;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchData();
    });
  }

  void _fetchData() {
    Provider.of<TokoProvider>(context, listen: false).fetchToko(
      keyword: _searchController.text,
      kecamatan: _selectedKecamatan,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Toko'),
      ),
      body: Column(
        children: [
          // Search and Filter section
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Cari nama toko...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    onChanged: (value) {
                      _fetchData();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Consumer<TokoProvider>(
                  builder: (context, provider, child) {
                    final kecamatanList = provider.getKecamatanList();
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedKecamatan,
                          hint: const Text('Kecamatan'),
                          items: [
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text('Semua'),
                            ),
                            ...kecamatanList.map((k) => DropdownMenuItem(
                                  value: k,
                                  child: Text(k),
                                )),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedKecamatan = value;
                            });
                            _fetchData();
                          },
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          
          // List view
          Expanded(
            child: Consumer<TokoProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.tokoList.isEmpty) {
                  return const Center(child: Text('Tidak ada data toko ditemukan.'));
                }

                return ListView.builder(
                  itemCount: provider.tokoList.length,
                  padding: const EdgeInsets.all(16),
                  itemBuilder: (context, index) {
                    final toko = provider.tokoList[index];
                    return _buildTokoCard(context, toko);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTokoCard(BuildContext context, TokoModel toko) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailTokoScreen(toko: toko),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Foto
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: toko.foto != null
                    ? Image.file(
                        File(toko.foto!),
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        width: 80,
                        height: 80,
                        color: Colors.brown[100],
                        child: const Icon(Icons.store, color: Colors.brown, size: 40),
                      ),
              ),
              const SizedBox(width: 16),
              
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      toko.namaToko,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            toko.kecamatan,
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      toko.alamat,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13),
                    ),
                    if (toko.distance != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '${toko.distance!.toStringAsFixed(2)} km',
                          style: TextStyle(
                            color: Colors.blue[700],
                            fontSize: 12,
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
    );
  }
}
