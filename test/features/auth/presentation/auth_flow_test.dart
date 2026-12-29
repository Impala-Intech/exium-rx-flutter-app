import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/router/router.dart';
import 'package:exium_rx_app/features/auth/domain/entity/user_entity.dart';
import 'package:exium_rx_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/login.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/logout.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/reset_password.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/profile_image.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/restore_session.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/update_profile.dart';
import 'package:exium_rx_app/features/profile/presentation/bloc/edit_profile_bloc.dart';
import 'package:exium_rx_app/features/profile/presentation/bloc/profile_image_bloc.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/reset_password_bloc.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_totals.dart';
import 'package:exium_rx_app/features/doctor/domain/repositories/doctor_repository.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/create_doctor.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/set_rx_quantity.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_doctors.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_monthly_rx.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_doctor.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_rx_history.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/review_rx.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_day_rx.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/create_doctor_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/doctor_list_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/doctor_picker_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/monthly_rx_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/rx_history_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/rx_table.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/rx_summary.dart';
import 'package:exium_rx_app/features/report/domain/entity/colleague.dart';
import 'package:exium_rx_app/features/report/domain/entity/month_report.dart';
import 'package:exium_rx_app/features/report/domain/repositories/report_repository.dart';
import 'package:exium_rx_app/features/report/domain/usecases/get_colleagues.dart';
import 'package:exium_rx_app/features/report/domain/usecases/get_month_report.dart';
import 'package:exium_rx_app/features/report/presentation/bloc/colleagues_bloc.dart';
import 'package:exium_rx_app/features/report/presentation/bloc/month_report_bloc.dart';
import 'package:exium_rx_app/features/rm/domain/entity/colleague_doctor.dart';
import 'package:exium_rx_app/features/rm/domain/entity/region_rx.dart';
import 'package:exium_rx_app/features/rm/domain/repositories/rm_repository.dart';
import 'package:exium_rx_app/features/rm/domain/usecases/get_all_colleague_doctors.dart';
import 'package:exium_rx_app/features/rm/domain/usecases/get_colleague_doctors.dart';
import 'package:exium_rx_app/features/rm/domain/usecases/get_colleague_today.dart';
import 'package:exium_rx_app/features/rm/domain/usecases/get_region_rx.dart';
import 'package:exium_rx_app/features/rm/presentation/bloc/colleague_doctors_bloc.dart';
import 'package:exium_rx_app/features/rm/presentation/bloc/region_rx_bloc.dart';
import 'package:exium_rx_app/features/update/data/datasources/release_remote_data_source.dart';
import 'package:exium_rx_app/features/update/data/repositories/update_repository_impl.dart';
import 'package:exium_rx_app/features/update/domain/usecases/check_for_update.dart';
import 'package:exium_rx_app/features/update/domain/usecases/download_update.dart';
import 'package:exium_rx_app/features/update/domain/usecases/install_update.dart';
import 'package:exium_rx_app/features/update/presentation/bloc/update_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockDoctorRepository extends Mock implements DoctorRepository {}

class MockRmRepository extends Mock implements RmRepository {}

class MockReportRepository extends Mock implements ReportRepository {}

const user = UserEntity(userId: 'U00001', role: 'mio', fullName: 'Test User');

// A 1×1 transparent PNG
final onePixelPng = Uint8List.fromList(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
  ),
);

void main() {
  late MockAuthRepository repository;
  late MockDoctorRepository doctors;
  late MockRmRepository rm;
  late MockReportRepository reports;
  late StreamController<void> sessionExpired;

  setUpAll(() {
    registerFallbackValue(const QueryParams(page: 1, size: 1));
    registerFallbackValue(DateTime(2026));
    registerFallbackValue(RxStatus.pending);
    registerFallbackValue(const RegionRxFilter());
    registerFallbackValue(
      const ProfileInput(fullName: '', designation: '', email: '', mobile: ''),
    );
  });

  setUp(() {
    repository = MockAuthRepository();
    doctors = MockDoctorRepository();
    when(() => doctors.getDoctors(any())).thenAnswer(
      (_) async => const Right(DoctorPage(doctors: [], hasNext: false)),
    );
    when(() => doctors.getDayRx(any()))
        .thenAnswer((_) async => const Right([]));
    // The doctor's details are only shown, so the page works without them
    when(() => doctors.getDoctor(any()))
        .thenAnswer((_) async => const Left(ServerFailure('Not stubbed')));
    when(() => doctors.getRxHistory(any())).thenAnswer(
      (_) async => Right(
        RxPage(
          entries: [
            RxEntity(
              id: 1,
              doctorName: 'Test Doctor',
              quantity: 4,
              doctorId: 1,
              time: DateTime.utc(2026, 3, 9),
              status: RxStatus.approved,
            ),
          ],
          hasNext: false,
        ),
      ),
    );
    when(
      () => doctors.getMonthlyRx(
        year: any(named: 'year'),
        doctorId: any(named: 'doctorId'),
      ),
    ).thenAnswer(
      (invocation) async => Right([
        for (var month = 1; month <= 12; month++)
          MonthRx(
            month: DateTime(invocation.namedArguments[#year] as int, month),
            quantity: 100 + month,
          ),
      ]),
    );
    reports = MockReportRepository();
    when(reports.getColleagues).thenAnswer(
      (_) async => const Right([
        Colleague(
          userId: 'U00001',
          fullName: 'Mio User',
          designation: 'Medical Information Officer',
          areaName: 'Area 1',
          regionName: 'Region A',
          rm: ColleagueRm(
            userId: 'U00002',
            fullName: 'Rm User',
            regionName: 'Region A',
          ),
        ),
        Colleague(
          userId: 'U00004',
          fullName: 'Other Mio',
          rm: ColleagueRm(userId: 'U00005', fullName: 'Other Rm'),
        ),
      ]),
    );
    when(
      () => reports.getMonthReport(
        month: any(named: 'month'),
        compareMonth: any(named: 'compareMonth'),
        userId: any(named: 'userId'),
      ),
    ).thenAnswer((invocation) async {
      final compareMonth =
          invocation.namedArguments[#compareMonth] as DateTime?;
      return Right(
        MonthReport(
          month: invocation.namedArguments[#month] as DateTime,
          compareMonth: compareMonth,
          quantity: 9,
          compareQuantity: compareMonth == null ? null : 4,
          doctors: [
            DoctorMonthRx(
              doctorId: 1,
              doctorName: 'Test Doctor',
              quantity: 9,
              compareQuantity: compareMonth == null ? null : 4,
            ),
          ],
        ),
      );
    });
    rm = MockRmRepository();
    when(
      () => rm.getRegionRx(
        any(),
        page: any(named: 'page'),
        size: any(named: 'size'),
      ),
    ).thenAnswer(
      (_) async => Right(
        RegionRxPage(
          entries: [
            RxEntity(
              id: 2,
              doctorId: 1,
              doctorName: 'Region Doctor',
              quantity: 7,
              time: DateTime.utc(2026, 3, 9),
              status: RxStatus.pending,
              addedBy: 'Mio User',
            ),
          ],
          hasNext: false,
          totalCount: 1,
        ),
      ),
    );
    when(
      () => rm.getColleagueDoctors(
        any(),
        page: any(named: 'page'),
        size: any(named: 'size'),
      ),
    ).thenAnswer(
      (_) async => const Right(
        ColleagueDoctorsPage(
          doctors: [
            ColleagueDoctor(
              doctorId: 1,
              doctorName: 'Region Doctor',
              masterId: 'M1',
              quantity: 7,
              entries: 2,
            ),
            ColleagueDoctor(
              doctorId: 3,
              doctorName: 'Quiet Doctor',
              quantity: 0,
              entries: 0,
            ),
          ],
          hasNext: false,
          totalCount: 2,
        ),
      ),
    );
    sessionExpired = StreamController<void>.broadcast();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    // A phone's height, so the rows fit under the user's card
    tester.view
      ..physicalSize = const Size(800, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = AuthBloc(
      login: Login(repository),
      restoreSession: RestoreSession(repository),
      logout: Logout(repository),
      onSessionExpired: sessionExpired.stream,
    );
    final router = AppRouter(
      authBloc: bloc,
      createResetPasswordBloc: () =>
          ResetPasswordBloc(ResetPassword(repository)),
      createEditProfileBloc: () => EditProfileBloc(UpdateProfile(repository)),
      createDoctorListBloc: () => DoctorListBloc(
        getDoctors: GetDoctors(doctors),
        getDayRx: GetDayRx(doctors),
        setRxQuantity: SetRxQuantity(doctors),
      ),
      createDoctorBloc: () => CreateDoctorBloc(CreateDoctor(doctors)),
      createRxHistoryBloc: () => RxHistoryBloc(
        getRxHistory: GetRxHistory(doctors),
        getDoctor: GetDoctor(doctors),
        reviewRx: ReviewRx(doctors),
      ),
      createMonthlyRxBloc: () => MonthlyRxBloc(GetMonthlyRx(doctors)),
      createDoctorMonthlyRxBloc: () =>
          DoctorMonthlyRxBloc(GetMonthlyRx(doctors)),
      createMonthReportBloc: (month, {required requiresColleague}) =>
          MonthReportBloc(
            GetMonthReport(reports),
            month: month,
            requiresColleague: requiresColleague,
          ),
      createDoctorPickerBloc: () => DoctorPickerBloc(GetDoctors(doctors)),
      createRegionRxBloc: () => RegionRxBloc(GetRegionRx(rm)),
      createColleagueDoctorsBloc: () => ColleagueDoctorsBloc(
        getColleagueDoctors: GetColleagueDoctors(rm),
        getColleagueToday: GetColleagueToday(GetAllColleagueDoctors(rm)),
        reviewRx: ReviewRx(doctors),
      ),
      createColleaguesBloc: () => ColleaguesBloc(GetColleagues(reports)),
      loadAllColleagueDoctors: GetAllColleagueDoctors(rm).call,
    );
    addTearDown(() {
      router.dispose();
      bloc.close();
    });

    final images = ProfileImageBloc(
      getImage: GetProfileImage(repository),
      uploadImage: UploadProfileImage(repository),
      removeImage: RemoveProfileImage(repository),
      authBloc: bloc,
    );
    addTearDown(images.close);

    // Can't install, so it doesn't check GitHub on launch
    final updates = UpdateRepositoryImpl(
      remote: ReleaseRemoteDataSourceImpl(
        Dio(),
        releasesUrl: 'https://api.test/api/v1/app/releases',
      ),
      currentVersion: '1.0.0',
      downloadDirectory: () async => Directory.systemTemp,
    );
    final update = UpdateBloc(
      checkForUpdate: CheckForUpdate(updates),
      downloadUpdate: DownloadUpdate(updates),
      installUpdate: InstallUpdate(updates),
      currentVersion: '1.0.0',
      canInstall: false,
    );
    addTearDown(update.close);

    bloc.add(const AuthStarted());
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: bloc),
          BlocProvider.value(value: images),
          BlocProvider.value(value: update),
        ],
        child: MaterialApp.router(routerConfig: router.config),
      ),
    );
    await tester.pumpAndSettle();
  }

  void restoreWith(Either<Failure, UserEntity> result) =>
      when(repository.restoreSession).thenAnswer((_) async => result);

  void loginWith(Either<Failure, UserEntity> result) => when(
    () => repository.login(
      username: any(named: 'username'),
      password: any(named: 'password'),
    ),
  ).thenAnswer((_) async => result);

  Future<void> openProfile(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
  }

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> submitLogin(WidgetTester tester) async {
    await tester.enterText(find.byType(TextFormField).at(0), ' U00001 ');
    await tester.enterText(find.byType(TextFormField).at(1), ' secret ');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
  }

  testWidgets('logs in, then out', (tester) async {
    restoreWith(const Left(SessionExpiredFailure()));
    loginWith(const Right(user));
    when(repository.logout).thenAnswer((_) async => const Right(unit));
    await pumpApp(tester);

    await submitLogin(tester);
    expect(find.text('Exium Rx Generation'), findsOneWidget);
    verify(() => repository.login(username: 'U00001', password: ' secret '))
        .called(1);

    await openProfile(tester);
    expect(find.text('Test User'), findsOneWidget);
    await tester.ensureVisible(find.text('Log out'));
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Log in'), findsOneWidget);
  });

  const rmUser = UserEntity(userId: 'U00002', role: 'rm', fullName: 'Rm User');
  Future<void> pickColleague(WidgetTester tester, String name) async {
    await tester.tap(
      find.widgetWithIcon(InputChip, Icons.person_search_outlined),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(name));
    await tester.pumpAndSettle();
  }

  RegionRxFilter lastRegionFilter() =>
      verify(
            () => rm.getRegionRx(
              captureAny(),
              page: any(named: 'page'),
              size: any(named: 'size'),
            ),
          ).captured.last
          as RegionRxFilter;

  RegionRxFilter lastColleagueFilter() =>
      verify(
            () => rm.getColleagueDoctors(
              captureAny(),
              page: any(named: 'page'),
              size: any(named: 'size'),
            ),
          ).captured.last
          as RegionRxFilter;

  testWidgets('shows an rm the report of a colleague once chosen', (
    tester,
  ) async {
    restoreWith(const Left(SessionExpiredFailure()));
    loginWith(const Right(rmUser));
    await pumpApp(tester);

    await submitLogin(tester);
    expect(find.text('Colleague Report'), findsOneWidget);
    expect(find.text('Select a colleague to see their report'), findsOneWidget);
    expect(find.text('Exium Rx Generation'), findsNothing);
    verifyNever(
      () => rm.getColleagueDoctors(
        any(),
        page: any(named: 'page'),
        size: any(named: 'size'),
      ),
    );

    await pickColleague(tester, 'All colleagues');
    expect(find.text('Region Doctor'), findsOneWidget);
    expect(find.text('2 entries'), findsOneWidget);
    // A doctor without any Rx is listed too
    expect(find.text('Quiet Doctor'), findsOneWidget);
    expect(find.text('0 Qty.'), findsOneWidget);
    expect(find.text('2 doctors'), findsOneWidget);
    expect(lastColleagueFilter().colleague?.userId, isNull);
    // Only for one colleague
    expect(find.byType(RxSummary), findsNothing);

    // Less today than in the report of all dates
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    when(
      () => rm.getColleagueDoctors(
        any(
          that: isA<RegionRxFilter>()
              .having((f) => f.from, 'from', today)
              .having((f) => f.to, 'to', today)
              .having((f) => f.colleague?.userId, 'userId', 'U00001'),
        ),
        page: any(named: 'page'),
        size: any(named: 'size'),
      ),
    ).thenAnswer(
      (_) async => const Right(
        ColleagueDoctorsPage(
          doctors: [
            ColleagueDoctor(
              doctorId: 1,
              doctorName: 'Region Doctor',
              quantity: 5,
              entries: 1,
            ),
            ColleagueDoctor(
              doctorId: 3,
              doctorName: 'Quiet Doctor',
              quantity: 0,
              entries: 0,
            ),
          ],
          hasNext: false,
          totalCount: 2,
        ),
      ),
    );
    await pickColleague(tester, 'Mio User');
    Finder inSummary(String text) =>
        find.descendant(of: find.byType(RxSummary), matching: find.text(text));
    expect(inSummary("Today's Rx"), findsOneWidget);
    expect(inSummary('5'), findsOneWidget);
    expect(inSummary('Doctors with Rx'), findsOneWidget);
    expect(inSummary('1'), findsOneWidget);
    expect(
      find.text('Designation  Medical Information Officer', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Region  Region A', findRichText: true), findsOneWidget);
    expect(lastColleagueFilter().colleague?.userId, 'U00001');

    // Below the colleague's details and the filters
    await tester.ensureVisible(find.text('Region Doctor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Region Doctor'));
    await tester.pumpAndSettle();
    expect(find.text('Rx entries of this doctor'), findsOneWidget);
    verify(
      () => doctors.getRxHistory(
        any(that: isA<QueryParams>().having((p) => p.doctorId, 'doctorId', 1)),
      ),
    ).called(1);
  });

  void stubPendingDoctors() =>
      when(
        () => rm.getColleagueDoctors(
          any(),
          page: any(named: 'page'),
          size: any(named: 'size'),
        ),
      ).thenAnswer(
        (_) async => const Right(
          ColleagueDoctorsPage(
            doctors: [
              ColleagueDoctor(
                doctorId: 1,
                doctorName: 'First Doctor',
                quantity: 7,
                entries: 2,
                statuses: {RxStatus.pending},
                pending: [(id: 11, quantity: 3), (id: 12, quantity: 4)],
              ),
              ColleagueDoctor(
                doctorId: 2,
                doctorName: 'Second Doctor',
                quantity: 2,
                entries: 1,
                statuses: {RxStatus.pending},
                pending: [(id: 21, quantity: 2)],
              ),
              ColleagueDoctor(
                doctorId: 3,
                doctorName: 'Done Doctor',
                quantity: 1,
                entries: 1,
                statuses: {RxStatus.approved},
              ),
            ],
            hasNext: false,
            totalCount: 3,
          ),
        ),
      );

  testWidgets('an rm approves the entries of today by doctor', (tester) async {
    restoreWith(const Right(rmUser));
    stubPendingDoctors();
    when(() => doctors.setRxStatus(any(), RxStatus.approved))
        .thenAnswer((_) async => const Right([]));
    await pumpApp(tester);
    tester.view.physicalSize = const Size(360, 1400);
    await pickColleague(tester, 'All colleagues');

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final filter = lastColleagueFilter();
    expect((filter.from, filter.to), (today, today));

    // A checkbox for the header and the two doctors with pending entries
    expect(find.byType(Checkbox), findsNWidgets(3));
    expect(find.text('Approve'), findsNWidgets(2));
    expect(find.widgetWithText(RxStatusBadge, 'Approved'), findsOneWidget);

    // One entry is approved at once
    await tester.tap(find.text('Approve').last);
    await tester.pumpAndSettle();
    verify(() => doctors.setRxStatus([21], RxStatus.approved)).called(1);
    expect(find.widgetWithText(RxStatusBadge, 'Approved'), findsNWidgets(2));
    expect(find.text('Rx entry approved'), findsOneWidget);

    // Several are confirmed first
    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();
    expect(find.text('Approve 2 Rx entries?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    verifyNever(() => doctors.setRxStatus([11, 12], RxStatus.approved));
  });

  testWidgets('an rm approves the selected doctors together', (tester) async {
    restoreWith(const Right(rmUser));
    stubPendingDoctors();
    var result = const Left<Failure, List<RxEntity>>(
      ServerFailure('Try later'),
    ) as Either<Failure, List<RxEntity>>;
    when(() => doctors.setRxStatus(any(), RxStatus.approved))
        .thenAnswer((_) async => result);
    await pumpApp(tester);
    await pickColleague(tester, 'All colleagues');

    Future<void> approveSelected() async {
      // The one in the bar, then the one in the dialog
      await tester.tap(find.text('Approve').last);
      await tester.pumpAndSettle();
      expect(find.text('Approve 3 Rx entries?'), findsOneWidget);
      await tester.tap(find.text('Approve').last);
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(find.text('2 doctors selected'), findsOneWidget);
    expect(find.text('Reject'), findsNothing);

    // They stay selected when it fails
    await approveSelected();
    expect(find.text('Try later'), findsOneWidget);
    expect(find.text('2 doctors selected'), findsOneWidget);

    result = const Right([]);
    ScaffoldMessenger.of(tester.element(find.text('First Doctor')))
        .removeCurrentSnackBar();
    await tester.pumpAndSettle();
    await approveSelected();
    verify(() => doctors.setRxStatus([11, 12, 21], RxStatus.approved))
        .called(2);
    expect(find.widgetWithText(RxStatusBadge, 'Approved'), findsNWidgets(3));
    expect(find.text('2 doctors selected'), findsNothing);
  });

  testWidgets('shows only the status outside the last 7 days', (tester) async {
    restoreWith(const Right(rmUser));
    stubPendingDoctors();
    await pumpApp(tester);
    await pickColleague(tester, 'All colleagues');

    await tester.tap(find.byTooltip('Show all dates'));
    await tester.pumpAndSettle();
    expect(find.text('Approve'), findsNothing);
    expect(find.byType(Checkbox), findsNothing);
    expect(find.widgetWithText(RxStatusBadge, 'Pending'), findsNWidgets(2));
    expect(find.widgetWithText(RxStatusBadge, 'Approved'), findsOneWidget);
  });

  testWidgets('searches the colleagues of an rm', (tester) async {
    restoreWith(const Right(rmUser));
    await pumpApp(tester);

    await tester.tap(
      find.widgetWithIcon(InputChip, Icons.person_search_outlined),
    );
    await tester.pumpAndSettle();
    expect(find.text('2 colleagues'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'other');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Other Mio'), findsOneWidget);
    expect(find.text('Mio User'), findsNothing);
    expect(find.text('All colleagues'), findsNothing);
  });

  testWidgets('shows an rm the last 7 days of a doctor', (tester) async {
    when(() => doctors.getDoctors(any())).thenAnswer(
      (_) async => const Right(
        DoctorPage(
          doctors: [
            DoctorEntity(
              id: 7,
              masterId: 'M7',
              childId: 'C7',
              fullName: 'Picked Doctor',
            ),
          ],
          hasNext: false,
        ),
      ),
    );
    restoreWith(const Right(rmUser));
    await pumpApp(tester);

    await openTab(tester, 'Doctors');
    expect(
      find.text('Select a doctor to see their last 7 days'),
      findsOneWidget,
    );

    await tester.tap(find.text('Select doctor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Master ID M7 · Chamber ID C7'));
    await tester.pumpAndSettle();
    expect(find.text('Region Doctor'), findsOneWidget);
    final filter = lastRegionFilter();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    expect(filter.doctor?.id, 7);
    expect(
      (filter.from, filter.to),
      (DateTime(today.year, today.month, today.day - 6), today),
    );
    expect(filter.colleague, isNull);
  });

  testWidgets('shows an rm the month report of a colleague, compared', (
    tester,
  ) async {
    restoreWith(const Right(rmUser));
    await pumpApp(tester);

    await openTab(tester, 'Monthly');
    expect(find.text('Select a colleague to see their report'), findsOneWidget);
    verifyNever(
      () => reports.getMonthReport(
        month: any(named: 'month'),
        compareMonth: any(named: 'compareMonth'),
        userId: any(named: 'userId'),
      ),
    );

    await pickColleague(tester, 'Mio User');
    expect(find.text('Region  Region A', findRichText: true), findsOneWidget);
    expect(find.text('Test Doctor'), findsOneWidget);
    expect(find.text('9 Qty.'), findsOneWidget);
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month);
    verify(() => reports.getMonthReport(month: thisMonth, userId: 'U00001'))
        .called(1);

    await tester.tap(find.text('Compare with a month'));
    await tester.pumpAndSettle();
    expect(find.text('Compare with'), findsOneWidget);
    // The month before is selected at first
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    final lastMonth = DateTime(now.year, now.month - 1);
    verify(
      () => reports.getMonthReport(
        month: thisMonth,
        compareMonth: lastMonth,
        userId: 'U00001',
      ),
    ).called(1);
    expect(find.text('+5'), findsWidgets);
    // The total and the doctor's
    expect(find.text('9'), findsNWidgets(2));
    expect(find.text('4'), findsOneWidget);

    await tester.tap(find.byTooltip('Stop comparing'));
    await tester.pumpAndSettle();
    expect(find.text('9 Qty.'), findsOneWidget);
  });

  testWidgets('keeps an rm out of the mio home', (tester) async {
    restoreWith(
      const Right(
        UserEntity(userId: 'U00002', role: 'rm', fullName: 'Rm User'),
      ),
    );
    await pumpApp(tester);
    expect(find.text('Colleague Report'), findsOneWidget);

    final router = GoRouter.of(tester.element(find.text('Colleague Report')));
    router.go(AppRoutes.home);
    await tester.pumpAndSettle();
    expect(find.text('Colleague Report'), findsOneWidget);
    expect(find.text('Exium Rx Generation'), findsNothing);
  });

  testWidgets('shows the dashboard to the roles without tabs', (tester) async {
    restoreWith(const Left(SessionExpiredFailure()));
    loginWith(
      const Right(
        UserEntity(userId: 'U00003', role: 'sm', fullName: 'Sm User'),
      ),
    );
    await pumpApp(tester);

    await submitLogin(tester);
    expect(find.text('Hello, Sm User'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await openProfile(tester);
    expect(find.text('Sm User'), findsOneWidget);
  });

  testWidgets('shows a zm the report of an rm\'s colleague', (tester) async {
    restoreWith(const Left(SessionExpiredFailure()));
    loginWith(
      const Right(
        UserEntity(
          userId: 'U00006',
          role: 'zm',
          fullName: 'Zm User',
          designation: 'Zonal Manager',
          areaName: 'Zone North',
        ),
      ),
    );
    await pumpApp(tester);

    await submitLogin(tester);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Zm User'), findsOneWidget);
    expect(find.text('Zonal Manager'), findsOneWidget);
    expect(find.text('Zone  Zone North'), findsOneWidget);
    expect(find.text('Select an RM, then a colleague'), findsOneWidget);
    // No colleague until an rm is chosen
    expect(
      find.widgetWithIcon(InputChip, Icons.person_search_outlined),
      findsNothing,
    );

    await tester.tap(
      find.widgetWithIcon(InputChip, Icons.supervisor_account_outlined),
    );
    await tester.pumpAndSettle();
    expect(find.text('Other Rm'), findsOneWidget);
    await tester.tap(find.text('Rm User'));
    await tester.pumpAndSettle();
    expect(find.text('Select a colleague to see their report'), findsOneWidget);

    await tester.tap(
      find.widgetWithIcon(InputChip, Icons.person_search_outlined),
    );
    await tester.pumpAndSettle();
    // Only the rm's own, one at a time
    expect(find.text('All colleagues'), findsNothing);
    expect(find.text('Other Mio'), findsNothing);
    await tester.tap(find.text('Mio User'));
    await tester.pumpAndSettle();

    expect(lastColleagueFilter().colleague?.userId, 'U00001');
    expect(find.text('Download'), findsOneWidget);
    // Below the profile, the rm, the colleague and the filters
    await tester.scrollUntilVisible(
      find.text('Region Doctor'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Region Doctor'), findsOneWidget);
  });

  testWidgets('shows why a login failed', (tester) async {
    restoreWith(const Left(SessionExpiredFailure()));
    loginWith(const Left(InvalidCredentialFailure()));
    await pumpApp(tester);

    await submitLogin(tester);

    expect(find.text('Invalid username or password'), findsOneWidget);
  });

  testWidgets('does not send an empty form', (tester) async {
    restoreWith(const Left(SessionExpiredFailure()));
    await pumpApp(tester);

    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Username is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets('can retry when the session check is offline', (tester) async {
    restoreWith(const Left(NetworkFailure()));
    await pumpApp(tester);

    restoreWith(const Right(user));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Exium Rx Generation'), findsOneWidget);
  });

  testWidgets('returns to login when the session expires', (tester) async {
    restoreWith(const Right(user));
    await pumpApp(tester);

    sessionExpired.add(null);
    await tester.pumpAndSettle();

    expect(find.text(const SessionExpiredFailure().message), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
  });

  testWidgets('changes the password', (tester) async {
    restoreWith(const Right(user));
    when(
      () => repository.resetPassword(
        currentPassword: 'old-password',
        newPassword: 'new-password',
      ),
    ).thenAnswer((_) async => const Right(unit));
    await pumpApp(tester);

    await openProfile(tester);
    await tester.tap(find.text('Change password'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'old-password');
    await tester.enterText(fields.at(1), 'new-password');
    await tester.enterText(fields.at(2), 'other-password');
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();
    expect(find.text("Passwords don't match"), findsOneWidget);

    await tester.enterText(fields.at(2), 'new-password');
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    expect(find.text('Password changed'), findsOneWidget);
    expect(find.text('Test User'), findsOneWidget);
  });

  // The button is below the photo and the fields, off a small screen
  Future<void> submitProfile(WidgetTester tester) async {
    await tester.ensureVisible(find.byType(ElevatedButton));
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();
  }

  testWidgets('updates the profile', (tester) async {
    restoreWith(const Right(user));
    const input = ProfileInput(
      fullName: 'New Name',
      designation: 'Senior MIO',
      email: 'new@example.com',
      mobile: '',
    );
    when(() => repository.updateProfile(input)).thenAnswer(
      (_) async => const Right(
        UserEntity(
          userId: 'U00001',
          role: 'mio',
          fullName: 'New Name',
          designation: 'Senior MIO',
          email: 'new@example.com',
        ),
      ),
    );
    await pumpApp(tester);
    // In the app bar and the user's card
    expect(find.text('TU'), findsNWidgets(2));

    await openProfile(tester);
    await tester.tap(find.text('Edit profile'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    expect(find.text('Test User'), findsOneWidget);
    await tester.enterText(fields.at(0), '  New Name ');
    await tester.enterText(fields.at(2), 'not-an-email');
    await submitProfile(tester);
    expect(find.text('Designation is required'), findsOneWidget);
    expect(find.text('Enter a valid email address'), findsOneWidget);
    verifyNever(() => repository.updateProfile(any()));

    await tester.enterText(fields.at(1), 'Senior MIO');
    await tester.enterText(fields.at(2), 'new@example.com');
    await submitProfile(tester);

    verify(() => repository.updateProfile(input)).called(1);
    expect(find.text('Profile updated'), findsOneWidget);
    // Back on the profile, with the new details
    expect(find.text('New Name'), findsOneWidget);
    expect(find.text('Senior MIO'), findsOneWidget);
    expect(find.text('new@example.com'), findsOneWidget);
  });

  testWidgets('loads the photo, and removes it', (tester) async {
    const withPhoto = UserEntity(
      userId: 'U00001',
      role: 'mio',
      fullName: 'Test User',
      imagePath: '/users/a.png',
    );
    restoreWith(const Right(withPhoto));
    when(repository.getProfileImage)
        .thenAnswer((_) async => Right(onePixelPng));
    when(repository.removeProfileImage)
        .thenAnswer((_) async => const Right(user));
    await pumpApp(tester);

    verify(repository.getProfileImage).called(1);
    // The photo instead of the initials
    expect(find.text('TU'), findsNothing);
    expect(find.bySemanticsLabel('Profile photo'), findsOneWidget);

    await openProfile(tester);
    await tester.tap(find.text('Edit profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Change photo'));
    await tester.pumpAndSettle();
    expect(find.text('Take a photo'), findsOneWidget);
    await tester.tap(find.text('Remove photo'));
    await tester.pumpAndSettle();

    verify(repository.removeProfileImage).called(1);
    expect(find.text('Photo removed'), findsOneWidget);
    expect(find.bySemanticsLabel('Profile photo'), findsNothing);
    expect(find.text('TU'), findsWidgets);
    // Not loaded again
    verifyNever(repository.getProfileImage);
  });

  final now = DateTime.now();
  final thisMonth = DateTime(now.year, now.month);
  String nameOf(DateTime month) =>
      const DefaultMaterialLocalizations().formatMonthYear(month);
  Future<Either<Failure, List<MonthRx>>> requestMonths(int? doctorId) =>
      doctors.getMonthlyRx(year: now.year, doctorId: doctorId);

  testWidgets('shows the months, and the doctors of a month', (tester) async {
    restoreWith(const Right(user));
    await pumpApp(tester);
    verifyNever(() => requestMonths(null));

    await openTab(tester, 'History');
    expect(find.text(nameOf(thisMonth)), findsOneWidget);
    expect(find.text('${100 + now.month} Qty.'), findsOneWidget);
    expect(
      find.textContaining(' Qty.', skipOffstage: false),
      findsNWidgets(now.month),
      reason: 'no months in the future',
    );
    verify(() => requestMonths(null)).called(1);

    await tester.tap(find.text(nameOf(thisMonth)));
    await tester.pumpAndSettle();
    expect(find.text(nameOf(thisMonth)), findsOneWidget);
    expect(find.text('Test Doctor'), findsOneWidget);
    expect(find.text('9 Qty.'), findsOneWidget);
    verify(() => reports.getMonthReport(month: thisMonth)).called(1);

    // Compared with the month before
    await tester.tap(find.text('Compare with a month'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    verify(
      () => reports.getMonthReport(
        month: thisMonth,
        compareMonth: DateTime(now.year, now.month - 1),
      ),
    ).called(1);
    expect(find.text('+5'), findsWidgets);

    // Back goes to the months, then to the home tab
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Total Rx of each month this year'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Exium Rx Generation'), findsOneWidget);

    // Entries may have been added
    await openTab(tester, 'History');
    verify(() => requestMonths(null)).called(1);
  });

  testWidgets('can retry when the months fail', (tester) async {
    restoreWith(const Right(user));
    when(() => requestMonths(null))
        .thenAnswer((_) async => const Left(NetworkFailure()));
    await pumpApp(tester);
    await openTab(tester, 'History');
    expect(find.text(const NetworkFailure().message), findsOneWidget);

    when(
      () => requestMonths(null),
    ).thenAnswer((_) async => Right([MonthRx(month: thisMonth, quantity: 5)]));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('5 Qty.'), findsOneWidget);
  });

  testWidgets('opens the Rx history of a doctor', (tester) async {
    when(() => doctors.getDoctors(any())).thenAnswer(
      (_) async => const Right(
        DoctorPage(
          doctors: [
            DoctorEntity(
              id: 7,
              masterId: 'M7',
              childId: 'C7',
              fullName: 'A & B Doctor',
            ),
          ],
          hasNext: false,
        ),
      ),
    );
    restoreWith(const Right(user));
    await pumpApp(tester);

    await tester.ensureVisible(find.text('A & B Doctor'));
    await tester.tap(find.text('A & B Doctor'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Rx history'));
    await tester.pumpAndSettle();

    expect(find.text('M7'), findsNothing, reason: 'the sheet is closed');
    expect(find.text('Master ID  M7', findRichText: true), findsOneWidget);
    expect(find.text('Chamber ID  C7', findRichText: true), findsOneWidget);
    expect(find.text('A & B Doctor'), findsOneWidget);
    expect(find.text('Mar 9, 2026'), findsOneWidget);
    expect(find.text('Test Doctor'), findsNothing);
    final params =
        verify(() => doctors.getRxHistory(captureAny())).captured.single
            as QueryParams;
    expect(params.toJson(), {'page': 1, 'size': 20, 'doctor_id': 7});

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Exium Rx Generation'), findsOneWidget);
  });

  testWidgets('shows the months of the selected doctor', (tester) async {
    when(() => doctors.getDoctors(any())).thenAnswer(
      (_) async => const Right(
        DoctorPage(
          doctors: [
            DoctorEntity(
              id: 7,
              masterId: 'M7',
              childId: 'C7',
              fullName: 'Picked Doctor',
              speciality: 'Cardiology',
              chamber: ' ',
            ),
          ],
          hasNext: false,
        ),
      ),
    );
    restoreWith(const Right(user));
    await pumpApp(tester);

    await openTab(tester, 'Doctor history');
    expect(find.textContaining(' Qty.'), findsNothing);
    verifyNever(
      () => doctors.getMonthlyRx(
        year: any(named: 'year'),
        doctorId: any(named: 'doctorId'),
      ),
    );

    await tester.tap(find.text('Select doctor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Master ID M7 · Chamber ID C7'));
    await tester.pumpAndSettle();
    expect(find.text('Picked Doctor'), findsOneWidget);
    expect(find.text('Cardiology'), findsOneWidget);
    expect(find.byIcon(Icons.location_on_outlined), findsNothing);
    expect(find.text(nameOf(thisMonth)), findsOneWidget);
    expect(find.text('${100 + now.month} Qty.'), findsOneWidget);
    verify(() => requestMonths(7)).called(1);

    // Kept when the tab is opened again
    await openTab(tester, 'Home');
    await openTab(tester, 'Doctor history');
    expect(find.text('Picked Doctor'), findsOneWidget);
    verify(() => requestMonths(7)).called(1);
  });

  testWidgets('filters the Rx history of a doctor by date', (tester) async {
    when(() => doctors.getDoctors(any())).thenAnswer(
      (_) async => const Right(
        DoctorPage(
          doctors: [
            DoctorEntity(
              id: 7,
              masterId: 'M7',
              childId: 'C7',
              fullName: 'Picked Doctor',
            ),
          ],
          hasNext: false,
        ),
      ),
    );
    QueryParams lastRequest() =>
        verify(() => doctors.getRxHistory(captureAny())).captured.single
            as QueryParams;
    restoreWith(const Right(user));
    await pumpApp(tester);
    await tester.ensureVisible(find.text('Picked Doctor'));
    await tester.tap(find.text('Picked Doctor'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Rx history'));
    await tester.pumpAndSettle();
    expect(lastRequest().from, isNull);

    // The 1st of this month is never in the future
    await tester.tap(find.text('All dates'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1').hitTestable().last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('1').hitTestable().last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    final both = lastRequest();
    expect((both.doctorId, both.from, both.to), (7, thisMonth, thisMonth));

    await tester.tap(find.byTooltip('Show all dates'));
    await tester.pumpAndSettle();
    expect(lastRequest().from, isNull);
    expect(find.text('All dates'), findsOneWidget);
  });
}
