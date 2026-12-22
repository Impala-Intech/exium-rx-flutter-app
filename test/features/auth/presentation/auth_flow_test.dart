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
import 'package:exium_rx_app/features/doctor/domain/usecases/get_doctors_rx.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_monthly_rx.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_rx_history.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_day_rx.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/create_doctor_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/doctor_list_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/doctor_picker_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/month_doctors_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/monthly_rx_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/rx_history_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:exium_rx_app/features/update/data/datasources/release_remote_data_source.dart';
import 'package:exium_rx_app/features/update/data/repositories/update_repository_impl.dart';
import 'package:exium_rx_app/features/update/domain/usecases/check_for_update.dart';
import 'package:exium_rx_app/features/update/domain/usecases/download_update.dart';
import 'package:exium_rx_app/features/update/domain/usecases/install_update.dart';
import 'package:exium_rx_app/features/update/presentation/bloc/update_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockDoctorRepository extends Mock implements DoctorRepository {}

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
  late StreamController<void> sessionExpired;

  setUpAll(() {
    registerFallbackValue(const QueryParams(page: 1, size: 1));
    registerFallbackValue(DateTime(2026));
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
    when(() => doctors.getDoctorsRx(any())).thenAnswer(
      (_) async => const Right(
        DoctorRxPage(
          doctors: [
            DoctorRx(doctorId: 1, doctorName: 'Test Doctor', quantity: 9),
          ],
          hasNext: false,
        ),
      ),
    );
    sessionExpired = StreamController<void>.broadcast();
  });

  Future<void> pumpApp(WidgetTester tester) async {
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
      createRxHistoryBloc: () => RxHistoryBloc(GetRxHistory(doctors)),
      createMonthlyRxBloc: () => MonthlyRxBloc(GetMonthlyRx(doctors)),
      createDoctorMonthlyRxBloc: () =>
          DoctorMonthlyRxBloc(GetMonthlyRx(doctors)),
      createMonthDoctorsBloc: (month) =>
          MonthDoctorsBloc(GetDoctorsRx(doctors), month: month),
      createDoctorPickerBloc: () => DoctorPickerBloc(GetDoctors(doctors)),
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
      remote: ReleaseRemoteDataSourceImpl(Dio()),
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
    expect(find.text('TU'), findsOneWidget);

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
    final params =
        verify(() => doctors.getDoctorsRx(captureAny())).captured.single
            as QueryParams;
    expect(
      (params.from, params.to),
      (thisMonth, DateTime(now.year, now.month + 1, 0)),
    );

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
