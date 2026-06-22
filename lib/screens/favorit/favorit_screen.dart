import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/favorit_provider.dart';
import '../../providers/auth_provider.dart';
import '../toko/detail_toko_screen.dart';

class FavoritScreen extends StatefulWidget {
  const FavoritScreen({Key? key}) : super(key: key);

  @override
  State<FavoritScreen> createState() => _FavoritScreenState();
}

class _FavoritScreenState extends State<FavoritScreen> {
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
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F0),
      appBar: AppBar(
        title: const Text(
          'Toko Favorit',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Consumer<FavoritProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.favoritToko.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.favorite_border_rounded, size: 64, color: Color(0xFF8D7E71)),
                  SizedBox(height: 16),
                  Text(
                    'Belum ada toko favorit',
                    style: TextStyle(color: Color(0xFF8D7E71), fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Toko yang Anda simpan akan muncul di sini',
                    style: TextStyle(color: Color(0xFF9E9285), fontSize: 13),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            itemCount: provider.favoritToko.length,
            itemBuilder: (context, index) {
              final toko = provider.favoritToko[index];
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
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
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
                            color: const Color(0xFFF3EDE4),
                            child: const Icon(Icons.store_outlined, color: Color(0xFF8D7E71)),
                          ),
                  ),
                  title: Text(
                    toko.namaToko,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF3E2723),
                      fontSize: 15,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      toko.alamat, 
                      maxLines: 2, 
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xFF5D4E43), fontSize: 12),
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.favorite_rounded, color: Colors.redAccent),
                    onPressed: () {
                      final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
                      if (user != null) {
                        provider.toggleFavorit(user.id!, toko);
                      }
                    },
                  ),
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
