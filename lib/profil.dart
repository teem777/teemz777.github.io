import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'services/auth_service.dart';
import 'login.dart';
import 'services/supabase_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ImagePicker _picker = ImagePicker();
  String _displayName = 'User';
  String _email = 'user@email.com';
  String? _avatarUrl;
  final AuthService _auth = AuthService();

  @override
  void initState() {
    super.initState();
    _email = _auth.currentUserEmail ?? _email;
    final name = _auth.currentUsername;
    if (name != null && name.isNotEmpty) {
      _displayName = name;
    } else if (_email.isNotEmpty) {
      _displayName = _email.split('@').first;
    }
    _avatarUrl = _auth.currentAvatarUrl;
  }

  Future<void> _changeAvatar() async {
    try {
      final img = await _picker.pickImage(source: ImageSource.gallery);
      if (img == null) return;
      final bytes = await img.readAsBytes();
      final path = 'avatars/${DateTime.now().millisecondsSinceEpoch}_' + img.name;
      final url = await SupabaseService().uploadFile(
        bucket: 'avatars',
        path: path,
        bytes: bytes,
        contentType: 'image/jpeg',
      );
      await _auth.updateAvatarUrl(url);
      if (mounted) setState(() => _avatarUrl = url);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Foto profil diperbarui')));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal ganti foto: $e')));
    }
  }

  Future<void> _editUsername() async {
    final controller = TextEditingController(text: _displayName);
    final newName = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Ganti Username'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Username',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(controller.text.trim()),
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
    if (newName != null && newName.isNotEmpty) {
      try {
        await _auth.updateUsername(newName);
        if (mounted) setState(() => _displayName = newName);
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal update username: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // subtle background decorations
        Positioned(
          left: -30,
          top: 100,
          child: Icon(
            Icons.qr_code_2,
            size: 180,
            color: Colors.black.withOpacity(0.035),
          ),
        ),
        Positioned(
          right: -10,
          bottom: 140,
          child: Icon(
            Icons.qr_code_scanner,
            size: 220,
            color: Colors.black.withOpacity(0.03),
          ),
        ),
        // overflow menu at top-right
        Positioned(
          right: 12,
          top: 6,
          child: PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'logout') {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Konfirmasi Logout'),
                    content: const Text('Apakah Anda yakin ingin logout?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
                      FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Logout')),
                    ],
                  ),
                );
                if (confirm == true) {
                  try {
                    await AuthService().signOut();
                  } catch (_) {}
                  if (context.mounted) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginPage()),
                      (route) => false,
                    );
                  }
                }
              }
            },
            itemBuilder: (ctx) => const [
              PopupMenuItem(value: 'logout', child: Text('Logout')),
            ],
          ),
        ),
        // centered profile card token
        Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 56.0),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Avatar with camera overlay button
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            CircleAvatar(
                              radius: 56,
                              backgroundColor: const Color(0xFFE0E0E0),
                              backgroundImage: _avatarUrl == null || _avatarUrl!.isEmpty ? null : NetworkImage(_avatarUrl!),
                              child: _avatarUrl == null || _avatarUrl!.isEmpty
                                  ? const Icon(Icons.person, size: 56, color: Colors.black45)
                                  : null,
                            ),
                            Positioned(
                              right: 4,
                              bottom: 4,
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: _changeAvatar,
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF646CFF),
                                      borderRadius: BorderRadius.circular(8),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.12),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(Icons.photo_camera, size: 16, color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Username centered directly under avatar
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _displayName,
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: _editUsername,
                              icon: const Icon(Icons.edit, size: 18, color: Color(0xFF646CFF)),
                              tooltip: 'Ganti username',
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _email,
                          style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                        ),
                        const SizedBox(height: 2),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}



