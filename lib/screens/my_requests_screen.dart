import 'dart:convert';
import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../services/bidding_service.dart';
import '../services/auth_service.dart';
import 'sitter_bids_screen.dart';
import 'active_order_screen.dart';

class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  List<dynamic> _myRequests = [];
  bool _isLoading = true;
  int? _currentUserId;

  @override
  void initState() {
    super.initState();
    _fetchMyRequests();
  }

  Future<void> _fetchMyRequests() async {
    String? token = await AuthService.getToken();
    if (token != null) {
      final parts = token.split('.');
      if (parts.length == 3) {
        String resp = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
        final decoded = jsonDecode(resp);
        _currentUserId = decoded['user_id'];
      }
    }

    final allRequests = await BiddingService.getAllRequests();

    if (mounted) {
      setState(() {
        if (_currentUserId != null) {
          _myRequests = allRequests.where((req) => req['user_id'] == _currentUserId).toList();
        }
        _isLoading = false;
      });
    }
  }

  // WIDGET KUSTOM: Status Badge Elegan
  Widget _buildStatusBadge(bool isMatched) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isMatched ? AppColors.successLight : AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isMatched ? "Sitter Terpilih" : "Menunggu Sitter",
        style: TextStyle(
          color: isMatched ? AppColors.success : AppColors.primaryDark,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Penitipan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _myRequests.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long_outlined, size: 64, color: AppColors.textHint.withOpacity(0.5)),
                      const SizedBox(height: 16),
                      const Text(
                        'Belum ada riwayat',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Anda belum pernah membuat pesanan penitipan.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  itemCount: _myRequests.length,
                  itemBuilder: (context, index) {
                    final req = _myRequests[index];
                    final String status = req['status'] ?? 'open';
                    final bool isMatched = status == 'matched' || status == 'completed';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          final reqId = req['ID'] ?? req['id'];
                          if (isMatched) {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => ActiveOrderScreen(petRequestId: reqId)));
                          } else {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => SitterBidsScreen(petRequestId: reqId)));
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: const Icon(Icons.pets, color: AppColors.primary, size: 24),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "${req['pet_name']} (${req['pet_type']})",
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Icon(Icons.location_on, size: 14, color: AppColors.textHint),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            req['location'] ?? '-',
                                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    _buildStatusBadge(isMatched),
                                  ],
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.only(top: 24.0),
                                child: Icon(Icons.chevron_right, color: AppColors.textHint),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}