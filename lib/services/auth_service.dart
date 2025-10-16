import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  String? get currentUserId => _client.auth.currentUser?.id;

  String? get currentUserEmail => _client.auth.currentUser?.email;

  /// Username is stored in user metadata under key 'username'
  String? get currentUsername {
    final meta = _client.auth.currentUser?.userMetadata;
    final value = meta == null ? null : meta['username'];
    return value is String ? value : null;
  }

  Future<User?> signInWithEmail(String email, String password) async {
    final res = await _client.auth.signInWithPassword(email: email, password: password);
    return res.user;
  }

  Future<User?> registerWithEmail(String email, String password, {String? username, String? avatarUrl}) async {
    final Map<String, dynamic> data = {};
    if (username != null && username.isNotEmpty) data['username'] = username;
    if (avatarUrl != null && avatarUrl.isNotEmpty) data['avatar_url'] = avatarUrl;
    final res = await _client.auth.signUp(
      email: email,
      password: password,
      data: data.isEmpty ? null : data,
    );
    return res.user;
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<User?> updateUsername(String username) async {
    final res = await _client.auth.updateUser(
      UserAttributes(data: { 'username': username }),
    );
    return res.user;
  }

  Future<User?> updateAvatarUrl(String avatarUrl) async {
    final res = await _client.auth.updateUser(
      UserAttributes(data: { 'avatar_url': avatarUrl }),
    );
    return res.user;
  }

  String? get currentAvatarUrl {
    final meta = _client.auth.currentUser?.userMetadata;
    final value = meta == null ? null : meta['avatar_url'];
    return value is String ? value : null;
  }
}


