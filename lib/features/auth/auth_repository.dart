import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers/app_providers.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(supabaseProvider)),
);

class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  Future<void> signIn(String email, String password) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signUp({
    required String nama,
    required String email,
    required String password,
    String? telepon,
  }) async {
    await _client.auth.signUp(
      email: email,
      password: password,
      data: {'nama': nama, 'telepon': telepon},
    );
  }

  Future<void> signOut() => _client.auth.signOut();
}
