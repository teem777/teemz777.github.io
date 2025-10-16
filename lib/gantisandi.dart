import 'package:flutter/material.dart';
import 'services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class GantiSandiPage extends StatefulWidget {
  const GantiSandiPage({super.key});

  @override
  State<GantiSandiPage> createState() => _GantiSandiPageState();
}

class _GantiSandiPageState extends State<GantiSandiPage> {
  final TextEditingController _emailController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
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
        child: Stack(
          children: [
            Positioned(
              right: -20,
              top: 120,
              child: Icon(
                Icons.qr_code_scanner,
                size: 200,
                color: Colors.black.withOpacity(0.03),
              ),
            ),
            Positioned(
              left: -30,
              bottom: 120,
              child: Icon(
                Icons.qr_code_2,
                size: 220,
                color: Colors.black.withOpacity(0.03),
              ),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 8),
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.lock_reset, color: Colors.blue.shade700, size: 32),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'GANTI KATA SANDI',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),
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
                              Text(
                                'Silakan masukkan email yang Anda daftarkan. Kami akan mengirim tautan untuk mengatur ulang kata sandi ke email tersebut.',
                                style: TextStyle(color: Colors.grey.shade800),
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                decoration: InputDecoration(
                                  hintText: 'Email',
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
                                  focusedBorder: const OutlineInputBorder(
                                    borderRadius: BorderRadius.all(Radius.circular(20)),
                                    borderSide: BorderSide(color: Color(0xFF0A5DB8), width: 1.5),
                                  ),
                                  prefixIcon: Icon(Icons.email_outlined, color: Colors.grey.shade700),
                                ),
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
                                          if (email.isEmpty) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(content: Text('Email wajib diisi')),
                                            );
                                            return;
                                          }
                                          setState(() => _loading = true);
                                          try {
                                            // Supabase reset password
                                            await Supabase.instance.client.auth.resetPasswordForEmail(
                                              email,
                                              redirectTo: null, // gunakan deeplink/web URL Anda jika perlu
                                            );
                                            if (!mounted) return;
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(content: Text('Tautan reset sandi telah dikirim ke email Anda')),
                                            );
                                          } catch (e) {
                                            if (!mounted) return;
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text('Gagal mengirim email: $e')),
                                            );
                                          } finally {
                                            if (mounted) setState(() => _loading = false);
                                          }
                                        },
                                  child: const Text(
                                    'Kirim',
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
