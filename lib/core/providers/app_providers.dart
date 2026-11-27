import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/profile.dart';

final supabaseProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

final authStateProvider = StreamProvider<AuthState>((ref) async* {
  final client = ref.watch(supabaseProvider);
  yield AuthState(AuthChangeEvent.initialSession, client.auth.currentSession);
  await for (final state in client.auth.onAuthStateChange) {
    yield state;
  }
});

final passwordRecoveryProvider = StateProvider<bool>((ref) => false);

final profileProvider =
    FutureProvider.family<Profile?, String>((ref, userId) async {
  final client = ref.watch(supabaseProvider);
  final row = await client
      .from('profiles')
      .select('id, nama, telepon, role')
      .eq('id', userId)
      .maybeSingle();
  return row == null ? null : Profile.fromMap(row);
});

String readableError(Object error) {
  if (error is AuthException) return error.message;
  if (error is PostgrestException) return error.message;
  return error.toString();
}
