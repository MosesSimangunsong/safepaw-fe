import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../utils/app_colors.dart';
import '../services/bidding_service.dart';
import '../services/auth_service.dart';

class BiddingRoomScreen extends StatefulWidget {
  final int petRequestId;

  const BiddingRoomScreen({super.key, required this.petRequestId});

  @override
  State<BiddingRoomScreen> createState() => _BiddingRoomScreenState();
}

class _BiddingRoomScreenState extends State<BiddingRoomScreen> {
  late WebSocketChannel _channel;
  List<dynamic> _bids = [];
  final TextEditingController _amountController = TextEditingController();

  bool _isLoading = true;
  bool _isSubmitting = false;
  int? _currentUserId;
  String? _currentUserRole;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    await _decodeUserToken();
    final existingBids = await BiddingService.getBids(widget.petRequestId);

    _channel = WebSocketChannel.connect(Uri.parse(BiddingService.wsUrl));
    _channel.stream.listen((message) {
      final data = jsonDecode(message);
      if (data['type'] == 'NEW_BID' && data['pet_request_id'] == widget.petRequestId) {
        if (mounted) {
          setState(() {
            _bids.add(data);
            _bids.sort((a, b) => (a['amount'] as num).compareTo(b['amount'] as num));
          });
        }
      }
    });

    if (mounted) {
      setState(() {
        _bids = existingBids;
        _bids.sort((a, b) => (a['amount'] as num).compareTo(b['amount'] as num));
        _isLoading = false;
      });
    }
  }

  Future<void> _decodeUserToken() async {
    String? token = await AuthService.getToken();
    if (token != null) {
      final parts = token.split('.');
      if (parts.length == 3) {
        String resp = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
        final decoded = jsonDecode(resp);
        setState(() {
          _currentUserId = decoded['user_id'];
          _currentUserRole = decoded['role'];
        });
      }
    }
  }

  @override
  void dispose() {
    _channel.sink.close();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _sendBid() async {
    if (_amountController.text.isEmpty || _currentUserId == null) return;
    setState(() => _isSubmitting = true);

    double amount = double.tryParse(_amountController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0.0;
    bool success = await BiddingService.submitBid(widget.petRequestId, _currentUserId!, amount);

    setState(() => _isSubmitting = false);
    if (success) {
      _amountController.clear();
      FocusScope.of(context).unfocus();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengirim tawaran'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.gavel_rounded, color: AppColors.primary, size: 22),
            SizedBox(width: 8),
            Text('Papan Lelang (Live)'),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // HEADER INFORMASI LELANG (ELEGAN & MODERN)
          Container(
            margin: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primaryLight.withOpacity(0.4),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primary.withOpacity(0.2)),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.primaryDark, size: 24),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Sistem Reverse-Auction memprioritaskan harga termurah. Pantau pergerakan harga secara real-time.",
                    style: TextStyle(fontSize: 13, color: AppColors.primaryDark, height: 1.4),
                  ),
                ),
              ],
            ),
          ),

          // DAFTAR LEADERBOARD
          Expanded(
            child: _bids.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.hourglass_empty_rounded, size: 48, color: AppColors.textHint.withOpacity(0.5)),
                        const SizedBox(height: 16),
                        const Text(
                          "Belum ada tawaran masuk.\nJadilah yang pertama!",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    itemCount: _bids.length,
                    itemBuilder: (context, index) {
                      final bid = _bids[index];
                      String sitterName = bid['Sitter'] != null ? bid['Sitter']['name'] : 'Sitter #${bid['sitter_id']}';
                      bool isLowest = index == 0;

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                        decoration: BoxDecoration(
                          color: isLowest ? AppColors.successLight : AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isLowest ? AppColors.success : AppColors.border,
                            width: isLowest ? 2 : 1,
                          ),
                          boxShadow: isLowest
                              ? [BoxShadow(color: AppColors.success.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4))]
                              : [],
                        ),
                        child: Row(
                          children: [
                            // Rank Badge
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: isLowest ? AppColors.success : AppColors.background,
                                shape: BoxShape.circle,
                                border: isLowest ? null : Border.all(color: AppColors.border),
                              ),
                              child: Center(
                                child: isLowest
                                    ? const Icon(Icons.emoji_events, color: Colors.white, size: 20)
                                    : Text('${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Sitter Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    sitterName,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: isLowest ? AppColors.success : AppColors.textPrimary,
                                    ),
                                  ),
                                  if (isLowest)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text('Penawaran Terbaik', style: TextStyle(fontSize: 12, color: AppColors.success.withOpacity(0.8), fontWeight: FontWeight.w600)),
                                    ),
                                ],
                              ),
                            ),
                            // Bid Amount
                            Text(
                              'Rp ${bid['amount'].toInt()}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isLowest ? AppColors.success : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),

          // AREA INPUT LELANG (KHUSUS SITTER)
          if (_currentUserRole == 'sitter')
            Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4)),
                ],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        decoration: InputDecoration(
                          hintText: 'Masukkan harga',
                          prefixText: 'Rp ',
                          prefixStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                          filled: true,
                          fillColor: AppColors.background,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _sendBid,
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Icon(Icons.send_rounded, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}