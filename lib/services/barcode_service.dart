import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/barcode.dart';

class BarcodeService {
  final SupabaseClient _client = Supabase.instance.client;

  String _table(String uid) => 'barcodes'; // gunakan kolom uid di tabel

  Future<Barcode> addBarcode({required String uid, required String value, String? imageUrl}) async {
    final row = {
      'uid': uid,
      'value': value,
      if (imageUrl != null) 'image_url': imageUrl,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    };
    final inserted = await _client.from(_table(uid)).insert(row).select().single();
    return Barcode.fromSupabase(inserted);
  }

  Stream<List<Barcode>> watchBarcodes({required String uid}) {
    final stream = _client
        .from(_table(uid))
        .stream(primaryKey: ['id'])
        .eq('uid', uid)
        .order('created_at', ascending: false);
    return stream.map((rows) => rows.map((r) => Barcode.fromSupabase(r)).toList());
  }

  Future<void> deleteBarcode({required String uid, required String barcodeId}) async {
    await _client.from(_table(uid)).delete().eq('id', barcodeId);
  }

  Future<List<Barcode>> fetchByValue({required String uid, required String value}) async {
    final rows = await _client.from(_table(uid)).select().eq('uid', uid).ilike('value', '%$value%').order('created_at');
    return List<Map<String, dynamic>>.from(rows).map(Barcode.fromSupabase).toList();
  }
}


