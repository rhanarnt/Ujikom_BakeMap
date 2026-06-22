import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../models/toko_model.dart';
import '../../providers/toko_provider.dart';
import '../toko/detail_toko_screen.dart';

/// Halaman Peta Lokasi yang menampilkan sebaran toko bahan kue dan dapat menggambarkan rute jalan nyata ke toko target.
class MapsScreen extends StatefulWidget {
  // Toko tujuan opsional untuk memfokuskan peta dan menggambarkan rute jalan
  final TokoModel? targetToko;

  const MapsScreen({Key? key, this.targetToko}) : super(key: key);

  @override
  State<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends State<MapsScreen> {
  final MapController _mapController = MapController();
  
  // Titik pusat default jika lokasi GPS pengguna tidak aktif (Pusat Kota Jember)
  final LatLng _defaultCenter = const LatLng(-8.1722, 113.6995);

  // Menyimpan daftar titik koordinat rute jalan nyata dari OSRM
  List<LatLng> _routePoints = [];
  
  // Menyimpan status pencarian rute asinkron
  bool _isFetchingRoute = false;

  @override
  void initState() {
    super.initState();
    // Memulai pengambilan rute setelah frame pertama selesai dirender
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchRoute();
    });
  }

  /// Mengambil rute jalan nyata antara lokasi pengguna saat ini dan koordinat toko tujuan.
  Future<void> _fetchRoute() async {
    if (widget.targetToko == null) return;
    
    final provider = Provider.of<TokoProvider>(context, listen: false);
    
    // Jika lokasi GPS pengguna belum terdeteksi, minta lokasi terlebih dahulu
    if (provider.currentPosition == null) {
      await provider.getUserLocation();
    }
    
    if (provider.currentPosition == null) return;
    
    setState(() {
      _isFetchingRoute = true;
    });
    
    final start = LatLng(provider.currentPosition!.latitude, provider.currentPosition!.longitude);
    final end = LatLng(widget.targetToko!.latitude, widget.targetToko!.longitude);
    
    // Memanggil API OSRM untuk mendapatkan rute jalan
    final route = await _getRouteFromOSRM(start, end);
    
    if (mounted) {
      setState(() {
        _routePoints = route;
        _isFetchingRoute = false;
      });
    }
  }

  /// Menghubungi OSRM API (Open Source Routing Machine) untuk mendapatkan garis rute berkendara nyata.
  Future<List<LatLng>> _getRouteFromOSRM(LatLng start, LatLng end) async {
    try {
      final client = HttpClient();
      // OSRM membutuhkan format: [longitude],[latitude]
      final uri = Uri.parse(
          'https://router.project-osrm.org/route/v1/driving/${start.longitude},${start.latitude};${end.longitude},${end.latitude}?overview=full&geometries=geojson');
      
      final request = await client.getUrl(uri);
      final response = await request.close();
      
      if (response.statusCode == 200) {
        final responseBody = await response.transform(utf8.decoder).join();
        final data = json.decode(responseBody);
        final List<LatLng> points = [];
        
        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final List coordinates = data['routes'][0]['geometry']['coordinates'];
          for (var coord in coordinates) {
            // Urutan koordinat GeoJSON adalah [longitude, latitude]
            points.add(LatLng(coord[1], coord[0]));
          }
        }
        return points;
      }
    } catch (e) {
      debugPrint('Error mendapatkan rute OSRM: $e');
    }
    // Fallback: mengembalikan garis lurus jika jaringan bermasalah
    return [start, end];
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TokoProvider>(context);

    // Menentukan titik pusat awal dan tingkat perbesaran peta
    LatLng center = _defaultCenter;
    double zoom = 13.0;

    if (widget.targetToko != null) {
      center = LatLng(widget.targetToko!.latitude, widget.targetToko!.longitude);
      zoom = 15.0;
    } else if (provider.currentPosition != null) {
      center = LatLng(provider.currentPosition!.latitude, provider.currentPosition!.longitude);
      zoom = 14.0;
    }

    // Membuat kumpulan penanda (markers) lokasi pada peta
    List<Marker> markers = [];
    
    // Menambahkan marker untuk seluruh toko bahan kue
    for (var toko in provider.tokoList) {
      markers.add(
        Marker(
          width: 48.0,
          height: 48.0,
          point: LatLng(toko.latitude, toko.longitude),
          child: GestureDetector(
            onTap: () {
              // Membuka halaman detail toko ketika marker ditekan
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => DetailTokoScreen(toko: toko)),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFD4A373), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF3E2723).withOpacity(0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.bakery_dining_outlined,
                  color: Color(0xFF3E2723),
                  size: 24.0,
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Menambahkan marker posisi GPS pengguna saat ini
    if (provider.currentPosition != null) {
      markers.add(
        Marker(
          width: 48.0,
          height: 48.0,
          point: LatLng(provider.currentPosition!.latitude, provider.currentPosition!.longitude),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF3E2723),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF3E2723).withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Center(
              child: Icon(
                Icons.my_location_rounded,
                color: Color(0xFFD4A373),
                size: 22.0,
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F0),
      appBar: AppBar(
        title: const Text(
          'Peta Lokasi & Rute',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF3E2723)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          // Tampilan Peta OpenStreetMap
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(32),
              topRight: Radius.circular(32),
            ),
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: center,
                initialZoom: zoom,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.bakemap_jember',
                ),
                // Menggambar rute jalan jika titik rute tersedia
                if (_routePoints.isNotEmpty)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: _routePoints,
                        color: const Color(0xFFD4A373), // Aksen madu hangat
                        strokeWidth: 5.0,
                        borderColor: const Color(0xFF3E2723), // Border cokelat
                        borderStrokeWidth: 1.5,
                      ),
                    ],
                  ),
                // Menggambar marker toko dan user
                MarkerLayer(
                  markers: markers,
                ),
              ],
            ),
          ),
          
          // Kartu Informasi Rute di bagian atas peta
          if (widget.targetToko != null)
            Positioned(
              top: 16,
              left: 24,
              right: 24,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF3E2723).withOpacity(0.06),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                  border: Border.all(color: const Color(0xFF3E2723).withOpacity(0.05), width: 1.5),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF3EDE4),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.directions_rounded,
                        color: Color(0xFF3E2723),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isFetchingRoute ? 'Mencari rute jalan...' : 'Rute Menuju Toko',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF8D7E71),
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.targetToko!.namaToko,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF3E2723),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Color(0xFF8D7E71)),
                      onPressed: () {
                        // Membatalkan rute dan membuka peta umum sebaran toko
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MapsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

          // Loading indicator ketika mengambil rute
          if (provider.isLoading || _isFetchingRoute)
            const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3E2723)),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (provider.currentPosition != null) {
            // Memindahkan fokus kamera peta ke lokasi GPS pengguna saat ini
            _mapController.move(
              LatLng(provider.currentPosition!.latitude, provider.currentPosition!.longitude), 
              15.0
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Lokasi tidak tersedia'),
                backgroundColor: Colors.orange,
              ),
            );
          }
        },
        backgroundColor: const Color(0xFF3E2723),
        foregroundColor: Colors.white,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.my_location_rounded, color: Color(0xFFD4A373)),
      ),
    );
  }
}
