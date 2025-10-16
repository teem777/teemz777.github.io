import 'package:flutter/material.dart';
import 'services/auth_service.dart';
import 'services/barcode_service.dart';

class BarcodePage extends StatefulWidget {
  const BarcodePage({super.key});

  @override
  State<BarcodePage> createState() => _BarcodePageState();
}

class _BarcodePageState extends State<BarcodePage> {
  final TextEditingController _codeController = TextEditingController();
  String? _searchedCode;
  final AuthService _auth = AuthService();
  final BarcodeService _service = BarcodeService();
  List<Map<String, String>> _results = [];
  bool _loading = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cari Barcode')),
      body: Stack(
        children: [
          // Decorative QR elements
          Positioned(
            right: -20,
            top: 80,
            child: Icon(
              Icons.qr_code_scanner,
              size: 180,
              color: Colors.black.withOpacity(0.035),
            ),
          ),
          Positioned(
            left: -30,
            bottom: 80,
            child: Icon(
              Icons.qr_code_2,
              size: 220,
              color: Colors.black.withOpacity(0.03),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Modern input + button group
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _codeController,
                          decoration: const InputDecoration(
                            hintText: 'Masukkan kode',
                            prefixIcon: Icon(Icons.numbers),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2F5E86),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 2,
                        ),
                        onPressed: () async {
                          final uid = _auth.currentUserId;
                          final q = _codeController.text.trim();
                          if (uid == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Anda harus login dulu')),
                            );
                            return;
                          }
                          setState(() { _loading = true; _searchedCode = q; });
                          try {
                            final list = await _service.fetchByValue(uid: uid, value: q);
                            if (!mounted) return;
                            setState(() {
                              _results = list.map((b) => {
                                'value': b.value,
                                'created_at': b.createdAt.toString(),
                                if (b.imageUrl != null) 'image_url': b.imageUrl!,
                              }).toList();
                            });
                          } catch (e) {
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Gagal memuat: $e')),
                            );
                          } finally {
                            if (mounted) setState(() => _loading = false);
                          }
                        },
                        icon: const Icon(Icons.search, color: Colors.white),
                        label: const Text('Cari', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: _searchedCode == null || _searchedCode!.isEmpty
                      ? const Center(child: Text('Masukkan kode lalu tekan Cari'))
                      : _loading
                          ? const Center(child: CircularProgressIndicator())
                          : _results.isEmpty
                              ? const Center(child: Text('Tidak ada hasil'))
                              : ListView.separated(
                                  itemCount: _results.length,
                                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                                  itemBuilder: (context, i) {
                                    final r = _results[i];
                                    final imageUrl = r['image_url'];
                                    return ListTile(
                                      onTap: imageUrl == null || imageUrl.isEmpty
                                          ? null
                                          : () {
                                              showDialog(
                                                context: context,
                                                builder: (_) {
                                                  return Dialog(
                                                    insetPadding: const EdgeInsets.all(16),
                                                    clipBehavior: Clip.antiAlias,
                                                    child: Stack(
                                                      children: [
                                                        InteractiveViewer(
                                                          minScale: 0.5,
                                                          maxScale: 5,
                                                          child: Image.network(imageUrl, fit: BoxFit.contain),
                                                        ),
                                                        Positioned(
                                                          left: 8,
                                                          bottom: 8,
                                                          child: Container(
                                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                            decoration: BoxDecoration(
                                                              color: Colors.black54,
                                                              borderRadius: BorderRadius.circular(6),
                                                            ),
                                                            child: Text(
                                                              r['value'] ?? '',
                                                              style: const TextStyle(color: Colors.white, fontSize: 12),
                                                            ),
                                                          ),
                                                        ),
                                                        Positioned(
                                                          right: 4,
                                                          top: 4,
                                                          child: IconButton(
                                                            icon: const Icon(Icons.close),
                                                            onPressed: () => Navigator.of(context).pop(),
                                                          ),
                                                        )
                                                      ],
                                                    ),
                                                  );
                                                },
                                              );
                                            },
                                      leading: imageUrl == null || imageUrl.isEmpty
                                          ? const Icon(Icons.qr_code)
                                          : ClipRRect(
                                              borderRadius: BorderRadius.circular(6),
                                              child: Image.network(
                                                imageUrl,
                                                width: 40,
                                                height: 40,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                      title: Text(r['value'] ?? ''),
                                      subtitle: Text(r['created_at'] ?? ''),
                                    );
                                  },
                                ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


