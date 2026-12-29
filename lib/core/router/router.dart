import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/router/app_shell.dart';
import 'package:exium_rx_app/features/auth/domain/entity/user_entity.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/reset_password_bloc.dart';
import 'package:exium_rx_app/features/auth/presentation/pages/login_page.dart';
import 'package:exium_rx_app/features/auth/presentation/pages/reset_password_page.dart';
import 'package:exium_rx_app/features/auth/presentation/pages/splash_page.dart';
import 'package:exium_rx_app/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/create_doctor_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/doctor_list_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/doctor_picker_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/monthly_rx_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/rx_history_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/pages/doctor_history_page.dart';
import 'package:exium_rx_app/features/doctor/presentation/pages/doctor_list_page.dart';
import 'package:exium_rx_app/features/doctor/presentation/pages/history_page.dart';
import 'package:exium_rx_app/features/doctor/presentation/pages/rx_history_page.dart';
import 'package:exium_rx_app/features/profile/presentation/bloc/edit_profile_bloc.dart';
import 'package:exium_rx_app/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:exium_rx_app/features/profile/presentation/pages/profile_page.dart';
import 'package:exium_rx_app/features/report/presentation/bloc/colleagues_bloc.dart';
import 'package:exium_rx_app/features/report/presentation/bloc/month_report_bloc.dart';
import 'package:exium_rx_app/features/report/presentation/pages/month_report_page.dart';
import 'package:exium_rx_app/features/rm/domain/entity/colleague_doctor.dart';
import 'package:exium_rx_app/features/rm/domain/entity/region_rx.dart';
import 'package:exium_rx_app/features/rm/presentation/bloc/colleague_doctors_bloc.dart';
import 'package:exium_rx_app/features/rm/presentation/bloc/region_rx_bloc.dart';
import 'package:exium_rx_app/features/rm/presentation/pages/rm_doctors_page.dart';
import 'package:exium_rx_app/features/rm/presentation/pages/rm_home_page.dart';
import 'package:exium_rx_app/features/zm/presentation/pages/zm_home_page.dart';
import 'package:exium_rx_app/features/zm/presentation/pages/zm_monthly_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

abstract class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';

  /// The mio's tabs.
  static const home = '/';
  static const history = '/history';
  static const doctorHistory = '/doctor-history';
  static const monthly = '/monthly';

  /// The rm's tabs: the report of a colleague, the last week of a doctor and
  /// the monthly report.
  static const rmHome = '/rm';
  static const rmDoctors = '$rmHome/doctors';
  static const rmMonthly = '$rmHome/monthly';

  /// The zm's tabs: those of an rm, for the mios of an rm they choose. They
  /// only view, and download the reports.
  static const zmHome = '/zm';
  static const zmDoctors = '$zmHome/doctors';
  static const zmMonthly = '$zmHome/monthly';

  /// Home for the roles without tabs.
  static const dashboard = '/dashboard';
  static const profile = '/profile';
  static const editProfile = '/profile/edit';
  static const resetPassword = '/reset-password';

  /// The Rx count of each doctor in a month.
  static String monthHistory(DateTime month) =>
      '$history/${month.year}/${month.month}';

  /// The Rx history of one doctor.
  static String doctorRxHistory(DoctorEntity doctor) =>
      doctorRxHistoryOf(doctor.id, doctor.fullName);

  static String doctorRxHistoryOf(int doctorId, String doctorName) => Uri(
    path: '/doctor/$doctorId/rx-history',
    queryParameters: {'name': doctorName},
  ).toString();

  /// Where the user starts after logging in.
  static String homeOf(UserEntity user) => user.isMio
      ? home
      : user.isRm
      ? rmHome
      : user.isZm
      ? zmHome
      : dashboard;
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
    required MonthReportBloc Function(
      DateTime month, {
      required bool requiresColleague,
    })
    createMonthReportBloc,
    required DoctorPickerBloc Function() createDoctorPickerBloc,
    required RegionRxBloc Function() createRegionRxBloc,
    required ColleagueDoctorsBloc Function() createColleagueDoctorsBloc,
    required ColleaguesBloc Function() createColleaguesBloc,
    required Future<Either<Failure, List<ColleagueDoctor>>> Function(
      RegionRxFilter filter,
    )
    loadAllColleagueDoctors,
  }) : _refresh = _StreamListenable(authBloc.stream) {
    // The order of the mio's branches below
    const historyIndex = 1;
    const doctorHistoryIndex = 2;
    const monthlyIndex = 3;
    Widget mioShell(
      BuildContext context,
      GoRouterState state,
      StatefulNavigationShell navigationShell,
    ) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => createMonthlyRxBloc()),
        BlocProvider(create: (_) => createDoctorMonthlyRxBloc()),
        // Here, so that it is loaded again each time its tab is opened
        BlocProvider(
          create: (_) {
            final now = DateTime.now();
            return createMonthReportBloc(
              DateTime(now.year, now.month),
              requiresColleague: false,
            );
          },
        ),
      ],
      child: AppShell(
        navigationShell: navigationShell,
        destinations: _mioTabs,
        // Every time, because entries are added on another tab. Keeps the
        // doctor.
        onTabOpened: (context, index) {
          if (index == historyIndex) {
            context.read<MonthlyRxBloc>().add(const MonthlyRxRequested());
          } else if (index == doctorHistoryIndex) {
            final bloc = context.read<DoctorMonthlyRxBloc>();
            if (bloc.state.doctor != null) bloc.add(const MonthlyRxRequested());
          } else if (index == monthlyIndex) {
            context.read<MonthReportBloc>().add(const MonthReportRequested());
          }
        },
      ),
    );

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
        // The mio's tabs
        StatefulShellRoute.indexedStack(
          builder: mioShell,
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.home,
                  builder: (context, state) => BlocProvider(
                    create: (_) =>
                        createDoctorListBloc()
                          ..add(const DoctorListRequested()),
                    child: DoctorListPage(createDoctorBloc: createDoctorBloc),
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
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.monthly,
                  builder: (context, state) => const MonthReportPage.own(),
                ),
              ],
            ),
          ],
        ),
        // The rm's tabs, limited by the API to the doctors of their region.
        // Each waits for a colleague or a doctor to be chosen.
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              AppShell(navigationShell: navigationShell, destinations: _rmTabs),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.rmHome,
                  builder: (context, state) => BlocProvider(
                    create: (_) => createColleagueDoctorsBloc(),
                    child: RmHomePage(
                      createColleaguesBloc: createColleaguesBloc,
                      loadDoctorsToApprove: loadAllColleagueDoctors,
                    ),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.rmDoctors,
                  builder: (context, state) => BlocProvider(
                    create: (_) => createRegionRxBloc(),
                    child: RmDoctorsPage(
                      createDoctorPickerBloc: createDoctorPickerBloc,
                    ),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.rmMonthly,
                  builder: (context, state) {
                    final now = DateTime.now();
                    return BlocProvider(
                      create: (_) => createMonthReportBloc(
                        DateTime(now.year, now.month),
                        requiresColleague: true,
                      )..add(const MonthReportRequested()),
                      child: MonthReportPage.colleagues(
                        createColleaguesBloc: createColleaguesBloc,
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
        // The zm's tabs, limited by the API to the doctors of their zone. The
        // reports wait for an rm, then a mio, to be chosen.
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              AppShell(navigationShell: navigationShell, destinations: _zmTabs),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.zmHome,
                  builder: (context, state) => ZmHomePage(
                    createColleaguesBloc: createColleaguesBloc,
                    createColleagueDoctorsBloc: createColleagueDoctorsBloc,
                    loadAllDoctors: loadAllColleagueDoctors,
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.zmDoctors,
                  builder: (context, state) => BlocProvider(
                    create: (_) => createRegionRxBloc(),
                    child: RmDoctorsPage(
                      createDoctorPickerBloc: createDoctorPickerBloc,
                    ),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.zmMonthly,
                  builder: (context, state) {
                    final now = DateTime.now();
                    return BlocProvider(
                      create: (_) => createMonthReportBloc(
                        DateTime(now.year, now.month),
                        requiresColleague: true,
                      )..add(const MonthReportRequested()),
                      child: ZmMonthlyPage(
                        createColleaguesBloc: createColleaguesBloc,
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path:
              '${AppRoutes.history}'
              r'/:year(\d{4})/:month(\d{1,2})',
          builder: (context, state) {
            final month = DateTime(
              int.parse(state.pathParameters['year']!),
              int.parse(state.pathParameters['month']!),
            );
            return BlocProvider(
              create: (_) =>
                  createMonthReportBloc(month, requiresColleague: false)
                    ..add(const MonthReportRequested()),
              child: const MonthReportPage.month(),
            );
          },
        ),
        GoRoute(
          path: r'/doctor/:id(\d+)/rx-history',
          builder: (context, state) {
            final doctorId = int.parse(state.pathParameters['id']!);
            return BlocProvider(
              create: (_) => createRxHistoryBloc()
                ..add(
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
          path: AppRoutes.dashboard,
          builder: (context, state) => const DashboardPage(),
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

  static const _mioTabs = [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home_rounded),
      label: 'Home',
    ),
    NavigationDestination(
      icon: Icon(Icons.calendar_month_outlined),
      selectedIcon: Icon(Icons.calendar_month_rounded),
      label: 'History',
    ),
    NavigationDestination(
      icon: Icon(Icons.receipt_long_outlined),
      selectedIcon: Icon(Icons.receipt_long_rounded),
      label: 'Doctor history',
    ),
    NavigationDestination(
      icon: Icon(Icons.event_note_outlined),
      selectedIcon: Icon(Icons.event_note_rounded),
      label: 'Monthly',
    ),
  ];

  static const _rmTabs = [
    NavigationDestination(
      icon: Icon(Icons.groups_outlined),
      selectedIcon: Icon(Icons.groups_rounded),
      label: 'Colleagues',
    ),
    NavigationDestination(
      icon: Icon(Icons.medical_services_outlined),
      selectedIcon: Icon(Icons.medical_services_rounded),
      label: 'Doctors',
    ),
    NavigationDestination(
      icon: Icon(Icons.calendar_month_outlined),
      selectedIcon: Icon(Icons.calendar_month_rounded),
      label: 'Monthly',
    ),
  ];

  static const _zmTabs = [
    NavigationDestination(
      icon: Icon(Icons.groups_outlined),
      selectedIcon: Icon(Icons.groups_rounded),
      label: 'Colleagues',
    ),
    NavigationDestination(
      icon: Icon(Icons.medical_services_outlined),
      selectedIcon: Icon(Icons.medical_services_rounded),
      label: 'Doctors',
    ),
    NavigationDestination(
      icon: Icon(Icons.calendar_month_outlined),
      selectedIcon: Icon(Icons.calendar_month_rounded),
      label: 'Monthly',
    ),
  ];

  static String? _redirect(AuthState state, String location) {
    switch (state) {
      case AuthInitial() || AuthRestoreFailed():
        return AppRoutes.splash;
      case Unauthenticated() || AuthLoginInProgress():
        return AppRoutes.login;
      case Authenticated(:final user):
        final home = AppRoutes.homeOf(user);
        final isPublic =
            location == AppRoutes.splash || location == AppRoutes.login;
        if (isPublic) return home;
        return _isAllowed(user, location) ? null : home;
    }
  }

  // Each role keeps to its own tabs. The pages that the tabs of both open,
  // and profile and password, are for all who may see them.
  static bool _isAllowed(UserEntity user, String location) {
    bool isUnder(String path) =>
        location == path || location.startsWith('$path/');

    if (isUnder(AppRoutes.rmHome)) return user.isRm;
    if (isUnder(AppRoutes.zmHome)) return user.isZm;
    if (location.startsWith('${AppRoutes.history}/')) {
      return user.isMio || user.isRm;
    }
    // A zm sees a doctor's history, but can't review it
    if (location.startsWith('/doctor/')) {
      return user.isMio || user.isRm || user.isZm;
    }
    if (location == AppRoutes.home ||
        location == AppRoutes.history ||
        location == AppRoutes.doctorHistory ||
        location == AppRoutes.monthly) {
      return user.isMio;
    }
    if (location == AppRoutes.dashboard) {
      return !user.isMio && !user.isRm && !user.isZm;
    }
    return true;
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
