import 'package:flutter/material.dart';
import '../services/bidding_service.dart';
import '../utils/app_colors.dart';
import 'bidding_room_screen.dart';

class FindSitterScreen extends StatefulWidget {
  const FindSitterScreen({super.key});

  @override
  State<FindSitterScreen> createState() => _FindSitterScreenState();
}

class _FindSitterScreenState extends State<FindSitterScreen> {
  List<dynamic> _requests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchRequests();
  }

  Future<void> _fetchRequests() async {
    final data = await BiddingService.getAllRequests();
    setState(() {
      _requests = data;
      _isLoading = false;
    });
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.textHint),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.4),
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
        title: const Text('Cari Pekerjaan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _requests.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off_rounded, size: 64, color: AppColors.textHint.withOpacity(0.5)),
                      const SizedBox(height: 16),
                      const Text(
                        'Papan Kosong',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Belum ada pesanan penitipan saat ini.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  itemCount: _requests.length,
                  itemBuilder: (context, index) {
                    final req = _requests[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 20),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // HEADER KARTU
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  req['pet_name'] ?? 'Hewan',
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryLight.withOpacity(0.5),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    req['pet_type'] ?? '-',
                                    style: const TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.w600, fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Divider(color: AppColors.border),
                            ),
                            
                            // BODY KARTU
                            _buildInfoRow(Icons.person_outline, "Pemilik: ${req['Owner'] != null ? req['Owner']['name'] : 'User'}"),
                            _buildInfoRow(Icons.location_on_outlined, req['location'] ?? '-'),
                            if (req['notes'] != null && req['notes'].toString().isNotEmpty)
                              _buildInfoRow(Icons.notes, req['notes']),

                            const SizedBox(height: 16),
                            
                            // TOMBOL AKSI FULL-WIDTH
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => BiddingRoomScreen(petRequestId: req['ID'])),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.success, // Gunakan hijau untuk aksi Sitter
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.local_offer_outlined, size: 18),
                                    SizedBox(width: 8),
                                    Text('Beri Penawaran Harga'),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}