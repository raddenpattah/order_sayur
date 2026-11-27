import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/providers/app_providers.dart';
import 'core/theme/app_theme.dart';
import 'features/admin/admin_page.dart';
import 'features/auth/login_page.dart';
import 'features/auth/password_reset_page.dart';
import 'features/produk/customer_shell.dart';

class IntelFreshApp extends ConsumerWidget {
  const IntelFreshApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(authStateProvider, (previous, next) {
      next.whenData((state) {
        if (state.event == AuthChangeEvent.passwordRecovery) {
          ref.read(passwordRecoveryProvider.notifier).state = true;
        } else if (state.event == AuthChangeEvent.signedOut) {
          ref.read(passwordRecoveryProvider.notifier).state = false;
        }
      });
    });
    final isPasswordRecovery = ref.watch(passwordRecoveryProvider);
    final authState = ref.watch(authStateProvider);
    return MaterialApp(
      title: 'IntelFresh',
      debugShowCheckedModeBanner: false,
      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: isPasswordRecovery
          ? const PasswordResetPage()
          : authState.when(
              loading: () => const _LoadingPage(),
              error: (error, stack) => _ErrorPage(error: error),
              data: (state) {
                final activeSession = state.session;
                if (activeSession == null) return const LoginPage();
                final profile =
                    ref.watch(profileProvider(activeSession.user.id));
                return profile.when(
                  loading: () => const _LoadingPage(),
                  error: (error, stack) => _ErrorPage(error: error),
                  data: (value) {
                    if (value == null) {
                      return const _ErrorPage(
                        error: 'Profil tidak ditemukan. Hubungi admin.',
                      );
                    }
                    return value.role == 'admin'
                        ? const AdminPage()
                        : const CustomerShell();
                  },
                );
              },
            ),
    );
  }
}

class _LoadingPage extends StatelessWidget {
  const _LoadingPage();

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
}

class _ErrorPage extends StatelessWidget {
  const _ErrorPage({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Terjadi kesalahan: $error'),
          ),
        ),
      );
}
