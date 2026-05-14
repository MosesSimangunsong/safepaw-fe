import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'sitter_bids_screen.dart'; // Pastikan file ini ada sesuai kode asli Anda
import '../services/bidding_service.dart';
import '../services/auth_service.dart';
import '../utils/app_colors.dart';

class CreateRequestScreen extends StatefulWidget {
  const CreateRequestScreen({super.key});

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final TextEditingController _petNameController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String _selectedHewan = 'Anjing';
  DateTimeRange? _selectedDateRange;

  bool _isLoading = false;
  String _userName = "Pemilik";

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  @override
  void dispose() {
    _petNameController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadUserName() async {
    String? token = await AuthService.getToken();
    if (token != null) {
      try {
        final parts = token.split('.');
        if (parts.length == 3) {
          String resp = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
          final decoded = jsonDecode(resp);
          if (mounted) {
            setState(() => _userName = decoded['name'] ?? "Pemilik");
          }
        }
      } catch (e) {
        debugPrint("Gagal decode nama: $e");
      }
    }
  }

  Future<void> _pickDateRange() async {
    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDateRange = picked);
    }
  }

  void _mulaiLelang() async {
    if (_petNameController.text.isEmpty ||
        _locationController.text.isEmpty ||
        _selectedDateRange == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama hewan, lokasi, dan tanggal wajib diisi!'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    int? newRequestId = await BiddingService.createPetRequest(
      _petNameController.text,
      _selectedHewan,
      _selectedDateRange!.start,
      _selectedDateRange!.end,
      _locationController.text,
      _notesController.text,
    );

    setState(() => _isLoading = false);

    if (newRequestId != null && mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => SitterBidsScreen(petRequestId: newRequestId),
        ),
      );
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal membuat pesanan lelang. Cek koneksi Anda.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  // WIDGET KUSTOM: Section Label
  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0, left: 4.0),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Pesanan Baru'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      // Tombol Submit diletakkan di bottomNavigationBar agar selalu terlihat (sticky)
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.background,
            border: const Border(top: BorderSide(color: AppColors.border)),
          ),
          child: ElevatedButton(
            onPressed: _isLoading ? null : _mulaiLelang,
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                  )
                : const Text('Siarkan Pesanan ke Sitter'),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Detail Penitipan',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Lengkapi data di bawah ini untuk memulai lelang pencarian Sitter terbaik.',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 32),

            // SECTION 1: DATA HEWAN
            _buildSectionTitle('Data Peliharaan', Icons.pets),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _petNameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'Nama Hewan (Contoh: Mochi)',
                      prefixIcon: Icon(Icons.badge_outlined, color: AppColors.textHint),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedHewan,
                    icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textHint),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.category_outlined, color: AppColors.textHint),
                    ),
                    items: ['Anjing', 'Kucing', 'Burung', 'Kelinci', 'Lainnya'].map((item) {
                      return DropdownMenuItem(value: item, child: Text(item));
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedHewan = val!),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // SECTION 2: WAKTU & LOKASI
            _buildSectionTitle('Waktu & Lokasi', Icons.calendar_month_outlined),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickDateRange,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.date_range, color: _selectedDateRange == null ? AppColors.textHint : AppColors.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _selectedDateRange == null
                                  ? 'Pilih Tanggal Mulai & Selesai'
                                  : '${DateFormat('dd MMM').format(_selectedDateRange!.start)}  -  ${DateFormat('dd MMM yyyy').format(_selectedDateRange!.end)}',
                              style: TextStyle(
                                color: _selectedDateRange == null ? AppColors.textHint : AppColors.textPrimary,
                                fontWeight: _selectedDateRange == null ? FontWeight.normal : FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _locationController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'Alamat / Area Penjemputan',
                      prefixIcon: Icon(Icons.location_on_outlined, color: AppColors.textHint),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // SECTION 3: CATATAN
            _buildSectionTitle('Catatan Tambahan (Opsional)', Icons.notes),
            TextField(
              controller: _notesController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Contoh: Alergi ayam, harus diajak jalan sore, dll.',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16), // Ruang ekstra agar scroll nyaman
          ],
        ),
      ),
    );
  }
}