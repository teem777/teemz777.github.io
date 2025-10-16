import 'package:flutter/material.dart';
import 'services/auth_service.dart';
import 'services/supabase_service.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';

class DaftarPage extends StatefulWidget {
  const DaftarPage({super.key});

  @override
  State<DaftarPage> createState() => _DaftarPageState();
}

class _DaftarPageState extends State<DaftarPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  final AuthService _auth = AuthService();
  final ImagePicker _picker = ImagePicker();
  Uint8List? _avatarBytes;
  String? _avatarFileName;

  Future<void> _pickAvatar() async {
    try {
      final img = await _picker.pickImage(source: ImageSource.gallery);
      if (img != null) {
        final bytes = await img.readAsBytes();
        setState(() {
          _avatarBytes = bytes;
          _avatarFileName = img.name;
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF2F2F2), Color(0xFFEAEAEA)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 8),
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person_add, color: Colors.blue.shade700, size: 32),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'DAFTAR',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Form card with subtle QR themed background
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        right: -10,
                        top: -10,
                        child: Icon(
                          Icons.qr_code_scanner,
                          size: 140,
                          color: Colors.black.withOpacity(0.03),
                        ),
                      ),
                      Positioned(
                        left: -16,
                        bottom: -12,
                        child: Icon(
                          Icons.qr_code_2,
                          size: 120,
                          color: Colors.black.withOpacity(0.03),
                        ),
                      ),
                      Card(
                        elevation: 6,
                        shadowColor: Colors.black.withOpacity(0.08),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        color: const Color(0xFFD2C6BB),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Avatar picker
                              GestureDetector(
                                onTap: _pickAvatar,
                                child: Container(
                                  height: 88,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: Colors.grey.shade300),
                                  ),
                                  child: Row(
                                    children: [
                                      const SizedBox(width: 12),
                                      CircleAvatar(
                                        radius: 28,
                                        backgroundColor: const Color(0xFFE0E0E0),
                                        backgroundImage: _avatarBytes == null ? null : MemoryImage(_avatarBytes!),
                                        child: _avatarBytes == null ? const Icon(Icons.person, color: Colors.black45) : null,
                                      ),
                                      const SizedBox(width: 12),
                                      const Expanded(child: Text('Pilih Foto Profil (opsional)')),
                                      const Padding(
                                        padding: EdgeInsets.only(right: 12),
                                        child: Icon(Icons.add_a_photo),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              _InputField(
                                controller: _usernameController,
                                hintText: 'Username',
                                keyboardType: TextInputType.text,
                                prefixIcon: Icons.person_outline,
                              ),
                              const SizedBox(height: 12),
                              _InputField(
                                controller: _emailController,
                                hintText: 'Email',
                                keyboardType: TextInputType.emailAddress,
                                prefixIcon: Icons.email_outlined,
                              ),
                              const SizedBox(height: 12),
                              _InputField(
                                controller: _passwordController,
                                hintText: 'Password',
                                obscureText: _obscure,
                                onToggleObscure: () => setState(() => _obscure = !_obscure),
                                prefixIcon: Icons.lock_outline,
                              ),
                              const SizedBox(height: 12),
                              _InputField(
                                controller: _confirmController,
                                hintText: 'Konfirmasi Password',
                                obscureText: _obscure,
                                onToggleObscure: () => setState(() => _obscure = !_obscure),
                                prefixIcon: Icons.lock_outline,
                              ),
                              const SizedBox(height: 16),
                          SizedBox(
                                height: 48,
                                child: FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFF0A5DB8),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                              onPressed: _loading
                                  ? null
                                  : () async {
                                      final email = _emailController.text.trim();
                                      final pass = _passwordController.text.trim();
                                      final confirm = _confirmController.text.trim();
                                      if (email.isEmpty || pass.isEmpty) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Email dan password wajib diisi')),
                                        );
                                        return;
                                      }
                                      if (pass != confirm) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Konfirmasi password tidak cocok')),
                                        );
                                        return;
                                      }
                                      setState(() => _loading = true);
                                      try {
                                        final username = _usernameController.text.trim();
                                        String? avatarUrl;
                                        if (_avatarBytes != null && _avatarFileName != null) {
                                          final path = 'avatars/${DateTime.now().millisecondsSinceEpoch}_' + _avatarFileName!;
                                          avatarUrl = await SupabaseService().uploadFile(
                                            bucket: 'avatars',
                                            path: path,
                                            bytes: _avatarBytes!,
                                            contentType: 'image/jpeg',
                                          );
                                        }
                                        final user = await _auth.registerWithEmail(email, pass, username: username, avatarUrl: avatarUrl);
                                        if (!mounted) return;
                                        if (user != null) {
                                          Navigator.of(context).pop();
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Registrasi berhasil, silakan login')),
                                          );
                                        } else {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Registrasi gagal')),
                                          );
                                        }
                                      } catch (e) {
                                        if (!mounted) return;
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Error: $e')),
                                        );
                                      } finally {
                                        if (mounted) setState(() => _loading = false);
                                      }
                                    },
                                  child: const Text(
                                    'Daftar',
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Center(
                                child: TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text('Sudah punya akun? Login'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final VoidCallback? onToggleObscure;
  final IconData? prefixIcon;

  const _InputField({
    required this.controller,
    required this.hintText,
    this.keyboardType,
    this.obscureText = false,
    this.onToggleObscure,
    this.prefixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      decoration: InputDecoration(
        hintText: hintText,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Color(0xFF0A5DB8), width: 1.5),
        ),
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, color: Colors.grey.shade700),
        suffixIcon: onToggleObscure == null
            ? null
            : IconButton(
                onPressed: onToggleObscure,
                icon: Icon(
                  obscureText ? Icons.visibility : Icons.visibility_off,
                  color: Colors.grey.shade600,
                ),
              ),
      ),
    );
  }
}


