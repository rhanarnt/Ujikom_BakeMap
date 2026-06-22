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
      backgroundColor: const Color(0xFFFAF6F0),
      appBar: AppBar(
        title: const Text(
          'Daftar Toko',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Search and Filter section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Color(0xFF2E2520), fontWeight: FontWeight.w600),
                    decoration: InputDecoration(
                      hintText: 'Cari nama toko...',
                      hintStyle: const TextStyle(color: Color(0xFF9E9285), fontWeight: FontWeight.w500),
                      prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF8D7E71)),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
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
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF3E2723).withOpacity(0.06), width: 1.5),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedKecamatan,
                          dropdownColor: Colors.white,
                          style: const TextStyle(color: Color(0xFF3E2723), fontWeight: FontWeight.w600),
                          hint: const Text('Kecamatan', style: TextStyle(color: Color(0xFF8D7E71), fontWeight: FontWeight.w500)),
                          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF8D7E71)),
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
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.storefront_rounded, size: 64, color: Color(0xFF8D7E71)),
                        SizedBox(height: 12),
                        Text(
                          'Tidak ada data toko ditemukan',
                          style: TextStyle(color: Color(0xFF8D7E71), fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: provider.tokoList.length,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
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
                // Foto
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
                          child: const Icon(Icons.store_outlined, color: Color(0xFF8D7E71), size: 36),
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
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF3E2723),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF8D7E71)),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              toko.kecamatan,
                              style: const TextStyle(
                                color: Color(0xFF8D7E71), 
                                fontSize: 13, 
                                fontWeight: FontWeight.w500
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
                        style: const TextStyle(fontSize: 12, color: Color(0xFF5D4E43), height: 1.3),
                      ),
                      if (toko.distance != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
  }
}
