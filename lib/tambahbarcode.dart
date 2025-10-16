import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'services/auth_service.dart';
import 'services/barcode_service.dart';
import 'services/supabase_service.dart';

class TambahBarcodePage extends StatefulWidget {
  const TambahBarcodePage({super.key});

  @override
  State<TambahBarcodePage> createState() => _TambahBarcodePageState();
}

class _TambahBarcodePageState extends State<TambahBarcodePage> {
  final TextEditingController _kodeController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  XFile? _pickedImage;
  Uint8List? _pickedBytes;
  bool _saving = false;
  final AuthService _auth = AuthService();
  final BarcodeService _barcodeService = BarcodeService();

  @override
  void dispose() {
    _kodeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null && mounted) {
        final bytes = await image.readAsBytes();
        setState(() {
          _pickedImage = image;
          _pickedBytes = bytes;
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal memilih gambar')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Barcode')),
      body: Stack(
        children: [
          // Decorative background related to barcode
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(
              Icons.qr_code_2,
              size: 260,
              color: Colors.black.withOpacity(0.03),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Kode input
                    Container(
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
                        controller: _kodeController,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.numbers),
                          hintText: 'Masukkan kode',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Gambar barcode picker
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 180,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade300),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: _pickedBytes == null
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_photo_alternate, size: 40, color: Colors.grey.shade700),
                                  const SizedBox(height: 8),
                                  Text('Tambahkan gambar barcode', style: TextStyle(color: Colors.grey.shade700)),
                                ],
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.memory(_pickedBytes!, fit: BoxFit.cover),
                              ),
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: _saving
                            ? null
                            : () async {
                                final uid = _auth.currentUserId;
                                final value = _kodeController.text.trim();
                                if (uid == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Anda harus login dulu')),
                                  );
                                  return;
                                }
                                if (value.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Kode tidak boleh kosong')),
                                  );
                                  return;
                                }
                                setState(() => _saving = true);
                                try {
                                  String? imageUrl;
                                  if (_pickedBytes != null && _pickedImage != null) {
                                    final fileName = _pickedImage!.name;
                                    final ext = fileName.split('.').last.toLowerCase();
                                    final contentType = ext == 'png'
                                        ? 'image/png'
                                        : ext == 'jpg' || ext == 'jpeg'
                                            ? 'image/jpeg'
                                            : 'application/octet-stream';
                                    final path = '${uid}/barcodes/${DateTime.now().millisecondsSinceEpoch}_' + fileName;
                                    imageUrl = await SupabaseService().uploadFile(
                                      bucket: 'barcodes',
                                      path: path,
                                      bytes: _pickedBytes!,
                                      contentType: contentType,
                                    );
                                  }
                                  await _barcodeService.addBarcode(uid: uid, value: value, imageUrl: imageUrl);
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Barcode tersimpan')),
                                  );
                                  Navigator.of(context).pop();
                                } catch (e) {
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Gagal menyimpan: $e')),
                                  );
                                } finally {
                                  if (mounted) setState(() => _saving = false);
                                }
                              },
                        icon: const Icon(Icons.save),
                        label: const Text('Simpan'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


