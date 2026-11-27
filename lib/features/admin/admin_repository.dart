import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/providers/app_providers.dart';

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepository(ref.watch(supabaseProvider)),
);

final adminOrdersProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  return ref
      .watch(supabaseProvider)
      .from('orders')
      .stream(primaryKey: ['id'])
      .order('created_at', ascending: false);
});

final adminProductsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref
      .watch(supabaseProvider)
      .from('products')
      .select('id, nama, satuan, stok, categories(nama)')
      .order('nama');
});

class DashboardStats {
  const DashboardStats({
    required this.omzetHariIni,
    required this.omzetKemarin,
    required this.jumlahPerStatus,
  });

  final int omzetHariIni;
  final int omzetKemarin;
  final Map<String, int> jumlahPerStatus;

  int get perubahanPersen => omzetKemarin == 0
      ? (omzetHariIni == 0 ? 0 : 100)
      : ((omzetHariIni - omzetKemarin) * 100 / omzetKemarin).round();
}

final adminStatsProvider = FutureProvider<DashboardStats>((ref) {
  return ref.watch(adminRepositoryProvider).getDashboardStats();
});

class AdminRepository {
  AdminRepository(this._client);

  final SupabaseClient _client;
  static const statuses = ['baru', 'disiapkan', 'diantar', 'selesai'];

  Future<DashboardStats> getDashboardStats() async {
    final now = DateTime.now();
    final startToday = DateTime(now.year, now.month, now.day).toUtc();
    final startTomorrow =
        DateTime(now.year, now.month, now.day + 1).toUtc();
    final result = await _client.rpc(
      'admin_dashboard_stats',
      params: {
        'p_start_today': startToday.toIso8601String(),
        'p_start_tomorrow': startTomorrow.toIso8601String(),
      },
    ) as Map<String, dynamic>;
    final counts = Map<String, dynamic>.from(
      result['jumlah_per_status'] as Map,
    );
    return DashboardStats(
      omzetHariIni: (result['omzet_hari_ini'] as num).toInt(),
      omzetKemarin: (result['omzet_kemarin'] as num).toInt(),
      jumlahPerStatus: {
        for (final status in statuses)
          status: (counts[status] as num).toInt(),
      },
    );
  }

  Future<void> advanceStatus(Map<String, dynamic> order) async {
    final next = switch (order['status'] as String) {
      'baru' => 'disiapkan',
      'disiapkan' => 'diantar',
      'diantar' => 'selesai',
      _ => null,
    };
    if (next == null) return;
    await _client
        .from('orders')
        .update({'status': next})
        .eq('id', order['id']);
  }

  Future<void> setStock(int productId, int stock) async {
    await _client.from('products').update({'stok': stock}).eq('id', productId);
  }
}
