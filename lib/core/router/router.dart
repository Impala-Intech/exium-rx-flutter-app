import 'dart:async';

import 'package:exium_rx_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:exium_rx_app/features/auth/presentation/cubit/reset_password_cubit.dart';
import 'package:exium_rx_app/features/auth/presentation/pages/login_page.dart';
import 'package:exium_rx_app/features/auth/presentation/pages/reset_password_page.dart';
import 'package:exium_rx_app/features/auth/presentation/pages/splash_page.dart';
import 'package:exium_rx_app/features/home/presentation/pages/home_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

abstract class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const home = '/';
  static const resetPassword = '/reset-password';
}

class AppRouter {
  AppRouter({
    required AuthBloc authBloc,
    required ResetPasswordCubit Function() createResetPasswordCubit,
  }) : _refresh = _StreamListenable(authBloc.stream) {
    config = GoRouter(
      initialLocation: AppRoutes.splash,
      refreshListenable: _refresh,
      redirect: (context, state) =>
          _redirect(authBloc.state, state.matchedLocation),
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          builder: (context, state) => const SplashPage(),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: AppRoutes.home,
          builder: (context, state) => const HomePage(),
        ),
        GoRoute(
          path: AppRoutes.resetPassword,
          builder: (context, state) => BlocProvider(
            create: (_) => createResetPasswordCubit(),
            child: const ResetPasswordPage(),
          ),
        ),
      ],
    );
  }

  final _StreamListenable _refresh;
  late final GoRouter config;

  static String? _redirect(AuthState state, String location) {
    switch (state) {
      case AuthInitial() || AuthRestoreFailed():
        return AppRoutes.splash;
      case Unauthenticated() || AuthLoginInProgress():
        return AppRoutes.login;
      case Authenticated():
        final isPublic =
            location == AppRoutes.splash || location == AppRoutes.login;
        return isPublic ? AppRoutes.home : null;
    }
  }

  void dispose() {
    config.dispose();
    _refresh.dispose();
  }
}

/// Lets GoRouter check the redirect again on every new state.
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
