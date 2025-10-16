import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:typed_data';

final SupabaseClient supabase = Supabase.instance.client;

class SupabaseService {
  Future<List<Map<String, dynamic>>> fetchFromTable(String table) async {
    final result = await supabase.from(table).select();
    return List<Map<String, dynamic>>.from(result);
  }

  Future<void> insertInto(String table, Map<String, dynamic> values) async {
    await supabase.from(table).insert(values);
  }

  Future<void> deleteById(String table, String id) async {
    await supabase.from(table).delete().eq('id', id);
  }

  Future<String> uploadFile({
    required String bucket,
    required String path,
    required Uint8List bytes,
    String contentType = 'application/octet-stream',
  }) async {
    await supabase.storage.from(bucket).uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: contentType, upsert: true),
        );
    return supabase.storage.from(bucket).getPublicUrl(path);
  }
}


