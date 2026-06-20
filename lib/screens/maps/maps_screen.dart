import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../models/toko_model.dart';
import '../../providers/toko_provider.dart';
import '../toko/detail_toko_screen.dart';

class MapsScreen extends StatefulWidget {
  final TokoModel? targetToko;

  const MapsScreen({Key? key, this.targetToko}) : super(key: key);

  @override
  State<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends State<MapsScreen> {
  final MapController _mapController = MapController();
  
  // Default to Jember center if location is unknown
  final LatLng _defaultCenter = const LatLng(-8.1722, 113.6995);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TokoProvider>(context);

    // Initial center point
    LatLng center = _defaultCenter;
    double zoom = 13.0;

    if (widget.targetToko != null) {
      center = LatLng(widget.targetToko!.latitude, widget.targetToko!.longitude);
      zoom = 16.0;
    } else if (provider.currentPosition != null) {
      center = LatLng(provider.currentPosition!.latitude, provider.currentPosition!.longitude);
      zoom = 14.0;
    }

    // Build markers
    List<Marker> markers = [];
    
    // Add toko markers
    for (var toko in provider.tokoList) {
      markers.add(
        Marker(
          width: 40.0,
          height: 40.0,
          point: LatLng(toko.latitude, toko.longitude),
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => DetailTokoScreen(toko: toko)),
              );
            },
            child: const Icon(
              Icons.location_on,
              color: Colors.orange,
              size: 40.0,
            ),
          ),
        ),
      );
    }

    // Add user marker if available
    if (provider.currentPosition != null) {
      markers.add(
        Marker(
          width: 40.0,
          height: 40.0,
          point: LatLng(provider.currentPosition!.latitude, provider.currentPosition!.longitude),
          child: const Icon(
            Icons.person_pin_circle,
            color: Colors.blue,
            size: 40.0,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Peta Toko'),
      ),
      body: Stack(
        children: [
          FlutterMap(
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
              MarkerLayer(
                markers: markers,
              ),
            ],
          ),
          if (provider.isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (provider.currentPosition != null) {
            _mapController.move(
              LatLng(provider.currentPosition!.latitude, provider.currentPosition!.longitude), 
              15.0
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Lokasi tidak tersedia')),
            );
          }
        },
        child: const Icon(Icons.my_location),
      ),
    );
  }
}
