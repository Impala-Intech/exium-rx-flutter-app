import 'package:dartz/dartz.dart' hide State;
import 'package:exium_rx_app/core/config/theme/app_colors.dart';
import 'package:exium_rx_app/core/config/theme/theme.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/features/auth/domain/entity/user_entity.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_day.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/review_rx.dart';
import 'package:exium_rx_app/features/report/domain/entity/colleague.dart';
import 'package:exium_rx_app/features/rm/domain/entity/colleague_doctor.dart';
import 'package:exium_rx_app/features/rm/domain/entity/region_rx.dart';
import 'package:exium_rx_app/features/rm/domain/repositories/rm_repository.dart';
import 'package:exium_rx_app/features/rm/domain/usecases/get_all_colleague_doctors.dart';
import 'package:exium_rx_app/features/rm/domain/usecases/get_colleague_doctors.dart';
import 'package:exium_rx_app/features/rm/domain/usecases/get_colleague_today.dart';
import 'package:exium_rx_app/features/rm/presentation/bloc/colleague_doctors_bloc.dart';
import 'package:exium_rx_app/features/rm/presentation/pages/rm_home_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../doctor/presentation/doctor_list_page_test.dart'
    show MockAuthBloc, MockDoctorRepository, profileImageBloc;

class MockRmRepository extends Mock implements RmRepository {}

ColleagueDoctor reportDoctor(
  int id, {
  int pending = 1,
  int quantity = 2,
}) => ColleagueDoctor(
  doctorId: id,
  doctorName: 'Doctor $id',
  quantity: quantity,
  entries: 1,
  pending: [for (var n = 0; n < pending; n++) (id: id * 1000 + n, quantity: 2)],
);

void main() {
  late MockDoctorRepository doctors;
  late MockRmRepository reports;

  setUpAll(() {
    registerFallbackValue(const RegionRxFilter());
    registerFallbackValue(RxStatus.approved);
  });

  setUp(() {
    doctors = MockDoctorRepository();
    reports = MockRmRepository();
    when(() => doctors.setRxStatus(any(), any()))
        .thenAnswer((_) async => const Right([]));
  });

  /// The list loads 20 doctors at a time, everything else 100.
  Future<void> pumpPage(
    WidgetTester tester, {
    required List<ColleagueDoctor> firstPage,
    required List<ColleagueDoctor> all,
    int daysBack = 0,
    RxStatus? status,
    String role = 'rm',
    Map<RxStatus, int>? counts,
  }) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    when(
      () => reports.getColleagueDoctors(
        any(),
        page: any(named: 'page'),
        size: any(named: 'size'),
      ),
    ).thenAnswer((call) async {
      final isList = call.namedArguments[#size] == 20;
      // The next page of the list fails to load
      if (isList && call.namedArguments[#page] != 1) {
        return const Left(ServerFailure());
      }
      return Right(
        ColleagueDoctorsPage(
          doctors: isList ? firstPage : all,
          hasNext: isList && firstPage.length < all.length,
          totalCount: all.length,
          statusCounts: counts,
        ),
      );
    });

    final auth = MockAuthBloc();
    when(() => auth.state)
        .thenReturn(Authenticated(UserEntity(userId: 'U1', role: role)));
    when(() => auth.stream).thenAnswer((_) => const Stream.empty());
    final loadAll = GetAllColleagueDoctors(reports);
    final today = RxDay.today.date;
    final bloc = ColleagueDoctorsBloc(
      getColleagueDoctors: GetColleagueDoctors(reports),
      getColleagueToday: GetColleagueToday(loadAll),
      reviewRx: ReviewRx(doctors),
    )..add(
        ColleagueDoctorsRequested(
          filter: RegionRxFilter(
            status: status,
            from: DateTime(today.year, today.month, today.day - daysBack),
            to: today,
            colleague: const ColleagueChoice.one(
              Colleague(userId: 'U2', fullName: 'Mio User'),
            ),
          ),
        ),
      );
    addTearDown(bloc.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider.value(value: bloc),
          BlocProvider(create: (_) => profileImageBloc(auth)),
        ],
        child: MaterialApp(
          theme: MaterialTheme(Typography.material2021().englishLike).light(),
          home: RmHomePage(
            createColleaguesBloc: () => throw UnimplementedError(),
            loadDoctorsToApprove: loadAll.call,
          ),
        ),
      ),
    );
    await settle(tester);
  }

  testWidgets('approves the doctors that are not loaded yet too', (
    tester,
  ) async {
    await pumpPage(
      tester,
      firstPage: [reportDoctor(1)],
      all: [reportDoctor(1), reportDoctor(2, pending: 120)],
      daysBack: 6,
      counts: {RxStatus.pending: 121, RxStatus.approved: 4},
    );
    expect(find.widgetWithText(FilterChip, 'Pending (121)'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, 'Approved (4)'), findsOneWidget);

    await tester.tap(find.text('Approve all'));
    await settle(tester);
    expect(find.text('Approve 121 Rx entries?'), findsOneWidget);
    verifyNever(() => doctors.setRxStatus(any(), any()));

    await tester.tap(find.widgetWithText(FilledButton, 'Approve').last);
    await settle(tester);

    final sent = verify(
      () => doctors.setRxStatus(captureAny(), RxStatus.approved),
    ).captured.cast<List<int>>();
    expect(sent.map((ids) => ids.length), [100, 21]);
    expect(sent.expand((ids) => ids).toSet(), {
      1000,
      for (var n = 0; n < 120; n++) 2000 + n,
    });
    expect(find.text('121 Rx entries approved'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, 'Pending (0)'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, 'Approved (125)'), findsOneWidget);
  });

  testWidgets('approves nothing when cancelled', (tester) async {
    await pumpPage(
      tester,
      firstPage: [reportDoctor(1)],
      all: [reportDoctor(1)],
    );

    await tester.tap(find.text('Approve all'));
    await settle(tester);
    await tester.tap(find.text('Cancel'));
    await settle(tester);

    verifyNever(() => doctors.setRxStatus(any(), any()));
  });

  testWidgets('the chips filter by status', (tester) async {
    final all = [reportDoctor(1)];
    await pumpPage(tester, firstPage: all, all: all);
    RxStatus? requested() =>
        (verify(
                  () => reports.getColleagueDoctors(
                    captureAny(),
                    page: 1,
                    size: 20,
                  ),
                ).captured.last
                as RegionRxFilter)
            .status;
    expect(requested(), isNull);

    for (final (label, status) in [
      ('Approved', RxStatus.approved),
      ('Pending', RxStatus.pending),
      ('Pending', null),
    ]) {
      await tester.tap(find.widgetWithText(FilterChip, label));
      await settle(tester);
      expect(requested(), status);
    }
  });

  for (final role in ['rm', 'zm']) {
    testWidgets('chips and green quantities for an $role', (tester) async {
      final all = [reportDoctor(1), reportDoctor(2, quantity: 0, pending: 0)];
      await pumpPage(tester, firstPage: all, all: all, role: role);
      Color? color(String text) =>
          tester.widget<Text>(find.text(text)).style?.color;

      final isRm = role == 'rm';
      expect(color('2 Qty.') == AppColors.success, isRm);
      expect(color('0 Qty.'), isNot(AppColors.success));
      expect(find.byType(FilterChip), findsNWidgets(isRm ? 2 : 0));
    });
  }

  for (final (name, daysBack, status, pending, role) in [
    ('older dates', 7, null, 1, 'rm'),
    ('another status', 0, RxStatus.approved, 1, 'rm'),
    ('nothing pending', 0, null, 0, 'rm'),
    ('a zm', 0, null, 1, 'zm'),
  ]) {
    testWidgets('has no approve all button for $name', (tester) async {
      final all = [reportDoctor(1, pending: pending)];
      await pumpPage(
        tester,
        firstPage: all,
        all: all,
        daysBack: daysBack,
        status: status,
        role: role,
      );

      expect(find.text('Doctor 1'), findsOneWidget);
      expect(find.text('Approve all'), findsNothing);
    });
  }
}

/// Bounded, because pumpAndSettle would time out on a spinner.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
