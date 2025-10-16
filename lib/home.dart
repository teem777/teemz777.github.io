import 'package:flutter/material.dart';
import 'barcode.dart';
import 'profil.dart';
import 'tambahbarcode.dart';
import 'services/auth_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  String _displayName = 'User';
  final AuthService _auth = AuthService();
  String? _avatarUrl;

  @override
  void initState() {
    super.initState();
    final name = _auth.currentUsername;
    if (name != null && name.isNotEmpty) {
      _displayName = name;
    } else {
      _displayName = _auth.currentUserEmail?.split('@').first ?? 'User';
    }
    _avatarUrl = _auth.currentAvatarUrl;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: _currentIndex == 0
          ? Stack(
              children: [
                // subtle decorative background icon
                Positioned(
                  right: -40,
                  bottom: -20,
                  child: Icon(
                    Icons.qr_code_2,
                    size: 220,
                    color: Colors.black.withOpacity(0.03),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header card with greeting and avatar (avatar on right)
                      Card(
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          child: Row(
                            children: [
                              // avatar at far left
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: const Color(0xFFE0E0E0),
                                backgroundImage: _avatarUrl == null || _avatarUrl!.isEmpty ? null : NetworkImage(_avatarUrl!),
                                child: _avatarUrl == null || _avatarUrl!.isEmpty
                                    ? const Icon(Icons.person, color: Colors.black54)
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              // greeting text to the right of avatar
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Halo, ' + _displayName + '!',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Selamat datang kembali',
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(flex: 2),
                      // Centered large modern primary button
                      Center(
                        child: Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF2F5E86), Color(0xFF2A4E72)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 16,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(24),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const BarcodePage()),
                                );
                              },
                              child: const Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.qr_code_scanner, color: Colors.white, size: 48),
                                    SizedBox(height: 12),
                                    Text(
                                      'Input Kode',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Spacer(flex: 2),
                      // Bottom filler info row to avoid emptiness, modern subtle
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.info_outline, size: 16, color: Colors.grey.shade600),
                          const SizedBox(width: 6),
                          Text(
                            'Gunakan tombol di atas untuk memasukkan kode',
                            style: TextStyle(color: Colors.grey.shade700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            )
          : const ProfilePage(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const TambahBarcodePage()),
          );
        },
        backgroundColor: const Color(0xFF2F5E86),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 60,
            child: Row(
              children: [
                Expanded(
                  child: _NavItem(
                    icon: Icons.home,
                    label: 'Home',
                    selected: _currentIndex == 0,
                    onTap: () => setState(() => _currentIndex = 0),
                  ),
                ),
                const SizedBox(width: 56), // space for FAB notch
                Expanded(
                  child: _NavItem(
                    icon: Icons.person,
                    label: 'Profil',
                    selected: _currentIndex == 1,
                    onTap: () => setState(() => _currentIndex = 1),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color active = const Color(0xFF2F5E86);
    final Color inactive = Colors.grey.shade600;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: selected ? active : inactive),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(color: selected ? active : inactive, fontSize: 12),
          ),
        ],
      ),
    );
  }
}



