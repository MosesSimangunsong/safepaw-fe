import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../utils/app_colors.dart';
import 'create_request_screen.dart';
import 'login_screen.dart';
import 'find_sitter_screen.dart';
import 'my_requests_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _userName = "Pengguna";
  String _userRole = "";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    String? token = await AuthService.getToken();
    if (token != null) {
      try {
        final parts = token.split('.');
        if (parts.length == 3) {
          String payload = parts[1];
          String normalized = base64Url.normalize(payload);
          String resp = utf8.decode(base64Url.decode(normalized));
          final decoded = jsonDecode(resp);

          setState(() {
            _userName = decoded['name'] ?? "Pengguna";
            _userRole = decoded['role'] ?? "";
            _isLoading = false;
          });
        }
      } catch (e) {
        debugPrint("Gagal decode token: $e");
        setState(() => _isLoading = false);
      }
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.pets, color: AppColors.primary, size: 24),
            SizedBox(width: 8),
            Text(
              'SafePaw',
              style: TextStyle(
                color: AppColors.primaryDark,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.textSecondary),
            onPressed: _logout,
            tooltip: 'Keluar',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER PROFILE SEBAGAI FOCAL POINT
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primaryLight,
                    child: Text(
                      _userName.isNotEmpty ? _userName[0].toUpperCase() : 'P',
                      style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Halo, ${_userName.split(' ')[0]}!",
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          _userRole == 'sitter' ? 'Mitra Pet Sitter' : 'Pemilik Hewan',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // RENDER DASHBOARD BERDASARKAN ROLE
              _userRole == 'sitter' ? _buildSitterDashboard() : _buildOwnerDashboard(),
            ],
          ),
        ),
      ),
    );
  }

  // --- TAMPILAN KHUSUS PET OWNER ---
  Widget _buildOwnerDashboard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Layanan Kami",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 16),
        _buildActionCard(
          title: "Minta Penitipan Baru",
          subtitle: "Siarkan pesanan penitipan hewan (Cage-free) hari ini.",
          icon: Icons.add_home_work_outlined,
          color: AppColors.primary,
          isPrimary: true,
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateRequestScreen()));
          },
        ),
        const SizedBox(height: 16),
        _buildActionCard(
          title: "Pantau Status Penitipan",
          subtitle: "Lihat riwayat pesanan dan status lelang anabul Anda.",
          icon: Icons.receipt_long_outlined,
          color: AppColors.textPrimary,
          isPrimary: false,
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const MyRequestsScreen()));
          },
        ),
      ],
    );
  }

  // --- TAMPILAN KHUSUS SITTER ---
  Widget _buildSitterDashboard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Peluang Pekerjaan",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 16),
        _buildActionCard(
          title: "Cari Papan Lelang",
          subtitle: "Temukan pemilik hewan di sekitarmu dan berikan penawaran terbaik.",
          icon: Icons.monetization_on_outlined,
          color: AppColors.success, // Gunakan warna Semantic Success (Hijau elegan)
          isPrimary: true,
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const FindSitterScreen()));
          },
        ),
      ],
    );
  }

  // --- WIDGET KUSTOM: KARTU AKSI MODERN ---
  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool isPrimary,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isPrimary ? color : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: isPrimary ? null : Border.all(color: AppColors.border),
          boxShadow: isPrimary
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  )
                ]
              : [],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isPrimary ? Colors.white.withOpacity(0.2) : color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 28,
                color: isPrimary ? Colors.white : color,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isPrimary ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: isPrimary ? Colors.white.withOpacity(0.9) : AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: isPrimary ? Colors.white : AppColors.textHint,
            ),
          ],
        ),
      ),
    );
  }
}