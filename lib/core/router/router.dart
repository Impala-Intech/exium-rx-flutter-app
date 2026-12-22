import 'dart:async';

import 'package:exium_rx_app/core/router/app_shell.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/reset_password_bloc.dart';
import 'package:exium_rx_app/features/auth/presentation/pages/login_page.dart';
import 'package:exium_rx_app/features/auth/presentation/pages/reset_password_page.dart';
import 'package:exium_rx_app/features/auth/presentation/pages/splash_page.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/create_doctor_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/doctor_list_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/doctor_picker_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/month_doctors_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/monthly_rx_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/rx_history_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/pages/doctor_history_page.dart';
import 'package:exium_rx_app/features/doctor/presentation/pages/doctor_list_page.dart';
import 'package:exium_rx_app/features/doctor/presentation/pages/history_page.dart';
import 'package:exium_rx_app/features/doctor/presentation/pages/month_history_page.dart';
import 'package:exium_rx_app/features/doctor/presentation/pages/rx_history_page.dart';
import 'package:exium_rx_app/features/profile/presentation/bloc/edit_profile_bloc.dart';
import 'package:exium_rx_app/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:exium_rx_app/features/profile/presentation/pages/profile_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

abstract class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const home = '/';
  static const history = '/history';
  static const doctorHistory = '/doctor-history';
  static const profile = '/profile';
  static const editProfile = '/profile/edit';
  static const resetPassword = '/reset-password';

  /// The Rx count of each doctor in a month.
  static String monthHistory(DateTime month) =>
      '$history/${month.year}/${month.month}';

  /// The Rx history of one doctor.
  static String doctorRxHistory(DoctorEntity doctor) => Uri(
    path: '/doctor/${doctor.id}/rx-history',
    queryParameters: {'name': doctor.fullName},
  ).toString();
}

class AppRouter {
  AppRouter({
    required AuthBloc authBloc,
    required ResetPasswordBloc Function() createResetPasswordBloc,
    required EditProfileBloc Function() createEditProfileBloc,
    required DoctorListBloc Function() createDoctorListBloc,
    required CreateDoctorBloc Function() createDoctorBloc,
    required RxHistoryBloc Function() createRxHistoryBloc,
    required MonthlyRxBloc Function() createMonthlyRxBloc,
    required DoctorMonthlyRxBloc Function() createDoctorMonthlyRxBloc,
    required MonthDoctorsBloc Function(DateTime month) createMonthDoctorsBloc,
    required DoctorPickerBloc Function() createDoctorPickerBloc,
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
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) => MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => createMonthlyRxBloc()),
              BlocProvider(create: (_) => createDoctorMonthlyRxBloc()),
            ],
            child: AppShell(navigationShell: navigationShell),
          ),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.home,
                  builder: (context, state) => BlocProvider(
                    create: (_) =>
                        createDoctorListBloc()
                          ..add(const DoctorListRequested()),
                    child: DoctorListPage(
                      createDoctorBloc: createDoctorBloc,
                    ),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.history,
                  builder: (context, state) => const HistoryPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.doctorHistory,
                  builder: (context, state) => DoctorHistoryPage(
                    createDoctorPickerBloc: createDoctorPickerBloc,
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '${AppRoutes.history}'
              r'/:year(\d{4})/:month(\d{1,2})',
          builder: (context, state) {
            final month = DateTime(
              int.parse(state.pathParameters['year']!),
              int.parse(state.pathParameters['month']!),
            );
            return BlocProvider(
              create: (_) =>
                  createMonthDoctorsBloc(month)
                    ..add(const MonthDoctorsRequested()),
              child: const MonthHistoryPage(),
            );
          },
        ),
        GoRoute(
          path: r'/doctor/:id(\d+)/rx-history',
          builder: (context, state) {
            final doctorId = int.parse(state.pathParameters['id']!);
            return BlocProvider(
              create: (_) =>
                  createRxHistoryBloc()..add(
                    RxHistoryRequested(
                      filter: RxHistoryFilter(
                        doctorId: doctorId,
                        // Missing when the page is opened by its address
                        doctor: state.extra as DoctorEntity?,
                      ),
                    ),
                  ),
              child: RxHistoryPage(
                doctorName: state.uri.queryParameters['name'],
              ),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.profile,
          builder: (context, state) => const ProfilePage(),
          routes: [
            GoRoute(
              path: 'edit',
              builder: (context, state) => BlocProvider(
                create: (_) => createEditProfileBloc(),
                child: const EditProfilePage(),
              ),
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.resetPassword,
          builder: (context, state) => BlocProvider(
            create: (_) => createResetPasswordBloc(),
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
