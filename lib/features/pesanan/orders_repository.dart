import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/app_providers.dart';

final customerOrdersProvider =
    StreamProvider<List<Map<String, dynamic>>>((ref) {
  final client = ref.watch(supabaseProvider);
  final userId = client.auth.currentUser!.id;
  return client
      .from('orders')
      .stream(primaryKey: ['id'])
      .eq('user_id', userId)
      .order('created_at', ascending: false);
});
