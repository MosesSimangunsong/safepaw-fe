import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import '../utils/app_colors.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String _selectedRole = 'owner';
  bool _isLoading = false;
  XFile? _ktpFile;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _ktpFile = pickedFile);
    }
  }

  Future<void> _handleRegister() async {
    if (_nameController.text.isEmpty || _emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Semua kolom teks harus diisi!')));
      return;
    }

    if (_selectedRole == 'sitter' && _ktpFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pet Sitter wajib mengunggah foto identitas (KTP).')));
      return;
    }

    setState(() => _isLoading = true);

    bool success = await AuthService.register(
      _nameController.text.trim(),
      _emailController.text.trim(),
      _passwordController.text,
      _selectedRole,
      ktpFile: _ktpFile,
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_selectedRole == 'sitter'
              ? 'Pendaftaran berhasil! Menunggu verifikasi tim SafePaw.'
              : 'Pendaftaran berhasil! Silakan masuk.'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pendaftaran gagal. Silakan coba lagi.'), backgroundColor: AppColors.error),
      );
    }
  }

  // WIDGET KUSTOM: Pilihan Role Modern
  Widget _buildRoleCard(String roleValue, String title, IconData icon) {
    bool isSelected = _selectedRole == roleValue;
    return GestureDetector(
      onTap: () => setState(() => _selectedRole = roleValue),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight.withOpacity(0.5) : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected 
              ? [BoxShadow(color: AppColors.primary.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4))] 
              : [],
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? AppColors.primary : AppColors.textHint, size: 32),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? AppColors.primaryDark : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Buat Akun', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary, letterSpacing: -0.5)),
              const SizedBox(height: 8),
              const Text('Bergabunglah dengan komunitas SafePaw', style: TextStyle(color: AppColors.textSecondary, fontSize: 15)),
              const SizedBox(height: 32),

              // PILIHAN ROLE (Interaktif & Modern)
              Row(
                children: [
                  Expanded(child: _buildRoleCard('owner', 'Pemilik Hewan', Icons.pets)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildRoleCard('sitter', 'Pet Sitter', Icons.home_repair_service_outlined)),
                ],
              ),
              const SizedBox(height: 32),

              TextField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(hintText: 'Nama Lengkap', prefixIcon: Icon(Icons.person_outline, color: AppColors.textHint)),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(hintText: 'Alamat Email', prefixIcon: Icon(Icons.email_outlined, color: AppColors.textHint)),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _passwordController,
                obscureText: true,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(hintText: 'Password', prefixIcon: Icon(Icons.lock_outline, color: AppColors.textHint)),
              ),
              const SizedBox(height: 24),

              // AREA UNGGAH KTP (Animasi Halus)
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: _selectedRole == 'sitter'
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: 24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text('Verifikasi Identitas', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                            const SizedBox(height: 8),
                            GestureDetector(
                              onTap: _pickImage,
                              child: Container(
                                height: 140,
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppColors.border, width: 2), // Dashed look idealnya, tapi solid halus juga premium
                                ),
                                child: _ktpFile == null
                                    ? Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
                                            child: const Icon(Icons.badge_outlined, size: 28, color: AppColors.primary),
                                          ),
                                          const SizedBox(height: 12),
                                          const Text('Tap untuk unggah foto KTP', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                                        ],
                                      )
                                    : ClipRRect(
                                        borderRadius: BorderRadius.circular(14),
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            kIsWeb ? Image.network(_ktpFile!.path, fit: BoxFit.cover) : Image.file(File(_ktpFile!.path), fit: BoxFit.cover),
                                            Container(color: Colors.black.withOpacity(0.4)), // Dark overlay
                                            const Center(
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(Icons.autorenew, color: Colors.white, size: 28),
                                                  SizedBox(height: 4),
                                                  Text('Ganti Foto', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),

              ElevatedButton(
                onPressed: _isLoading ? null : _handleRegister,
                child: _isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                    : const Text('Buat Akun Sekarang'),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}