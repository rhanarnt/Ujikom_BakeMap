import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/toko_provider.dart';
import '../auth/login_screen.dart';
import '../toko/daftar_toko_screen.dart';
import '../maps/maps_screen.dart';
import '../profile/profile_screen.dart';
import '../favorit/favorit_screen.dart';
import 'rekomendasi_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TokoProvider>(context, listen: false).fetchToko();
      Provider.of<TokoProvider>(context, listen: false).getUserLocation();
    });
  }

  void _logout() async {
    await Provider.of<AuthProvider>(context, listen: false).logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).currentUser;
    final tokoProvider = Provider.of<TokoProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F0),
      body: CustomScrollView(
        slivers: [
          // Minimalist & Clean AppBar
          SliverAppBar(
            expandedHeight: 120.0,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: const Color(0xFFFAF6F0),
            surfaceTintColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 24, bottom: 16, right: 24),
              title: const Text(
                'BakeMap Jember',
                style: TextStyle(
                  color: Color(0xFF3E2723),
                  fontWeight: FontWeight.w900,
                  fontSize: 22,
                  letterSpacing: -0.5,
                ),
              ),
              centerTitle: false,
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12.0),
                child: IconButton(
                  icon: const Icon(Icons.logout_rounded, color: Color(0xFF3E2723), size: 24),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                        backgroundColor: const Color(0xFFFAF6F0),
                        title: const Text(
                          'Keluar Aplikasi',
                          style: TextStyle(color: Color(0xFF3E2723), fontWeight: FontWeight.bold),
                        ),
                        content: const Text(
                          'Apakah Anda yakin ingin keluar dari akun Anda?',
                          style: TextStyle(color: Color(0xFF5D4E43)),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Batal', style: TextStyle(color: Color(0xFF8D7E71), fontWeight: FontWeight.w600)),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _logout();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.redAccent,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            child: const Text('Keluar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // User Profile Card (Floating Soft Shadow)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF3E2723).withOpacity(0.04),
                          blurRadius: 30,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18.0),
                      child: Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFFD4A373).withOpacity(0.3), width: 3),
                            ),
                            child: CircleAvatar(
                              radius: 28,
                              backgroundColor: const Color(0xFFF3EDE4),
                              backgroundImage: user?.foto != null ? FileImage(File(user!.foto!)) : null,
                              child: user?.foto == null 
                                  ? const Icon(Icons.person_outline_rounded, size: 28, color: Color(0xFF8D7E71)) 
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Halo, ${user?.nama ?? "Pengguna"} 👋',
                                  style: const TextStyle(
                                    fontSize: 18, 
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF3E2723),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  user?.email ?? "",
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF8D7E71),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Info/Stats Banner (Elegant Dark Chocolate Card)
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3E2723),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF3E2723).withOpacity(0.15),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Toko Terdaftar',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFFD4A373),
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            tokoProvider.isLoading
                                ? const SizedBox(
                                    width: 20, height: 20, 
                                    child: CircularProgressIndicator(color: Color(0xFFD4A373), strokeWidth: 2)
                                  )
                                : Text(
                                    '${tokoProvider.tokoList.length} Toko Kue',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.storefront_outlined, color: Color(0xFFD4A373), size: 32),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Section Title
                  const Text(
                    'Menu Eksplorasi',
                    style: TextStyle(
                      fontSize: 18, 
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF3E2723),
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Menu Grid - Elegant & Minimalist (No neon rainbow gradients)
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 1.1,
                    children: [
                      _buildPremiumMenuCard(
                        context,
                        title: 'Daftar Toko',
                        subtitle: 'Lihat semua toko',
                        icon: Icons.store_mall_directory_outlined,
                        accentColor: const Color(0xFFD4A373),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DaftarTokoScreen())),
                      ),
                      _buildPremiumMenuCard(
                        context,
                        title: 'Peta Lokasi',
                        subtitle: 'Temukan terdekat',
                        icon: Icons.map_outlined,
                        accentColor: const Color(0xFF5D4037),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MapsScreen())),
                      ),
                      _buildPremiumMenuCard(
                        context,
                        title: 'Rekomendasi',
                        subtitle: 'Pilihan terbaik',
                        icon: Icons.auto_awesome_outlined,
                        accentColor: const Color(0xFF8D7E71),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RekomendasiScreen())),
                      ),
                      _buildPremiumMenuCard(
                        context,
                        title: 'Tersimpan',
                        subtitle: 'Toko favoritmu',
                        icon: Icons.favorite_border_rounded,
                        accentColor: const Color(0xFFC18C5D),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoritScreen())),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  
                  // Menu Profile Terpisah agar Grid Simetris dan Premium
                  _buildProfileMenuRow(
                    context,
                    title: 'Profil Pengguna',
                    subtitle: 'Pengaturan akun & ganti password',
                    icon: Icons.person_outline_rounded,
                    accentColor: const Color(0xFF3E2723),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumMenuCard(BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return Container(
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
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          splashColor: accentColor.withOpacity(0.08),
          highlightColor: accentColor.withOpacity(0.04),
          child: Padding(
            padding: const EdgeInsets.all(18.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: accentColor, size: 24),
                ),
                const Spacer(),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: Color(0xFF3E2723),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 11,
                    color: Color(0xFF8D7E71),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileMenuRow(BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return Container(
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
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          splashColor: accentColor.withOpacity(0.08),
          highlightColor: accentColor.withOpacity(0.04),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: accentColor, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: Color(0xFF3E2723),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 11,
                          color: Color(0xFF8D7E71),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Color(0xFF8D7E71)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
