import 'package:flutter/foundation.dart';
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

  Future<void> sendPasswordResetEmail(String email) async {
    await _client.auth.resetPasswordForEmail(
      email,
      redirectTo: kIsWeb ? Uri.base.origin : null,
    );
  }

  Future<void> updatePassword(String password) async {
    await _client.auth.updateUser(UserAttributes(password: password));
  }
}

String passwordRecoveryErrorMessage(
  Object error, {
  required bool updatingPassword,
}) {
  if (error is AuthException) {
    final message = error.message.toLowerCase();
    if (error.statusCode == '429' || message.contains('rate limit')) {
      return 'Terlalu banyak permintaan. Tunggu sebentar lalu coba lagi.';
    }
    if (updatingPassword &&
        (message.contains('expired') ||
            message.contains('invalid') ||
            message.contains('otp'))) {
      return 'Tautan pemulihan tidak valid atau kedaluwarsa. Minta tautan baru.';
    }
    if (updatingPassword &&
        (message.contains('weak') ||
            message.contains('least') ||
            message.contains('character') ||
            message.contains('length'))) {
      return 'Kata sandi baru tidak memenuhi ketentuan. Gunakan minimal 6 karakter.';
    }
    if (updatingPassword && message.contains('same password')) {
      return 'Kata sandi baru harus berbeda dari kata sandi sebelumnya.';
    }
  }
  return updatingPassword
      ? 'Kata sandi gagal diperbarui. Periksa koneksi dan coba lagi.'
      : 'Email pemulihan gagal dikirim. Periksa alamat email dan coba lagi.';
}
