import 'package:flutter_test/flutter_test.dart';
import 'package:intelfresh/features/auth/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('password recovery error messages', () {
    test('rate limit error is shown in Indonesian', () {
      final error = AuthException('rate limit exceeded', statusCode: '429');

      expect(
        passwordRecoveryErrorMessage(error, updatingPassword: false),
        'Terlalu banyak permintaan. Tunggu sebentar lalu coba lagi.',
      );
    });

    test('expired recovery link is shown in Indonesian', () {
      final error = AuthException('Token expired');

      expect(
        passwordRecoveryErrorMessage(error, updatingPassword: true),
        'Tautan pemulihan tidak valid atau kedaluwarsa. Minta tautan baru.',
      );
    });

    test('unclassified errors still show an Indonesian message', () {
      expect(
        passwordRecoveryErrorMessage(
          Exception('network unavailable'),
          updatingPassword: false,
        ),
        'Email pemulihan gagal dikirim. Periksa alamat email dan coba lagi.',
      );
    });
  });
}
