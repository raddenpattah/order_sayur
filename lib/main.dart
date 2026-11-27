import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await dotenv.load(fileName: '.env');
  final url = dotenv.env['SUPABASE_URL'];
  final publishableKey = dotenv.env['SUPABASE_PUBLISHABLE_KEY'];
  if (url == null ||
      publishableKey == null ||
      url.isEmpty ||
      publishableKey.isEmpty) {
    throw StateError(
      'SUPABASE_URL dan SUPABASE_PUBLISHABLE_KEY wajib diisi di .env',
    );
  }
  await Supabase.initialize(url: url, publishableKey: publishableKey);
  runApp(const ProviderScope(child: IntelFreshApp()));
}
