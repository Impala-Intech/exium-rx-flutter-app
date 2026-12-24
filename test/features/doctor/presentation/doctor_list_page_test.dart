import 'dart:async';

import 'package:dartz/dartz.dart' hide State;
import 'package:exium_rx_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/profile_image.dart';
import 'package:exium_rx_app/features/profile/presentation/bloc/profile_image_bloc.dart';
import 'package:exium_rx_app/core/config/theme/theme.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/auth/domain/entity/user_entity.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_day.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/repositories/doctor_repository.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/create_doctor.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/set_rx_quantity.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_doctors.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_day_rx.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/create_doctor_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/doctor_list_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/pages/doctor_list_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockDoctorRepository extends Mock implements DoctorRepository {}

class MockAuthBloc extends Mock implements AuthBloc {}

class MockAuthRepository extends Mock implements AuthRepository {}

DoctorEntity doctor(int id) => DoctorEntity(
  id: id,
  masterId: 'M$id',
  childId: 'C$id',
  fullName: 'Doctor $id',
  degrees: 'MBBS',
  speciality: 'Cardiology',
  chamber: 'Chamber $id, Dhaka',
);

RxEntity rx(int id, int quantity, {RxStatus status = RxStatus.pending}) =>
    RxEntity(
      id: id,
      doctorId: 1,
      doctorName: 'Doctor 1',
      quantity: quantity,
      time: DateTime.utc(2026),
      status: status,
    );

// The user has no photo, so the repository isn't asked for one
ProfileImageBloc profileImageBloc(AuthBloc auth) {
  final repository = MockAuthRepository();
  return ProfileImageBloc(
    getImage: GetProfileImage(repository),
    uploadImage: UploadProfileImage(repository),
    removeImage: RemoveProfileImage(repository),
    authBloc: auth,
  );
}

void main() {
  late MockDoctorRepository repository;

  setUpAll(() {
    registerFallbackValue(const QueryParams(page: 1, size: 1));
    registerFallbackValue(DateTime(2026));
    registerFallbackValue(
      const CreateDoctorParams(masterId: '', childId: '', fullName: ''),
    );
    registerFallbackValue(rx(1, 1));
  });

  setUp(() {
    repository = MockDoctorRepository();
    when(() => repository.getDoctors(any())).thenAnswer(
      (_) async =>
          Right(DoctorPage(doctors: [doctor(1), doctor(2)], hasNext: false)),
    );
    when(() => repository.getDayRx(any()))
        .thenAnswer((_) async => Right([rx(1, 3)]));
  });

  Future<void> pumpPage(WidgetTester tester, {String role = 'mio'}) async {
    // A phone's height, so the rows fit under the user's card
    tester.view
      ..physicalSize = const Size(800, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final auth = MockAuthBloc();
    when(() => auth.state)
        .thenReturn(Authenticated(UserEntity(userId: 'U1', role: role)));
    when(() => auth.stream).thenAnswer((_) => const Stream.empty());
    final bloc = DoctorListBloc(
      getDoctors: GetDoctors(repository),
      getDayRx: GetDayRx(repository),
      setRxQuantity: SetRxQuantity(repository),
    )..add(const DoctorListRequested());
    // Not awaited: a save that still waits would never finish after the test
    addTearDown(() {
      bloc.close();
    });

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider.value(value: bloc),
          BlocProvider(create: (_) => profileImageBloc(auth)),
        ],
        child: MaterialApp(
          theme: MaterialTheme(Typography.material2021().englishLike).light(),
          home: DoctorListPage(
            createDoctorBloc: () => CreateDoctorBloc(CreateDoctor(repository)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the doctors with their quantity', (tester) async {
    await pumpPage(tester);

    expect(find.text('Doctor 1'), findsOneWidget);
    expect(find.text('Chamber 1, Dhaka'), findsOneWidget);
    expect(find.text('MBBS / Cardiology'), findsNothing);
    expect(find.text('3 Qty.'), findsOneWidget);
    expect(find.text('0 Qty.'), findsOneWidget);
    expect(find.text("Today's Rx"), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget, reason: 'only the search');
    final date = const DefaultMaterialLocalizations().formatShortMonthDay(
      RxDay.today.date,
    );
    expect(find.text('Today'), findsOneWidget);
    expect(find.text(date), findsOneWidget);
    verify(() => repository.getDayRx(RxDay.today.date)).called(1);
  });

  Finder field(int id) => find.descendant(
    of: find.byKey(ValueKey(id)),
    matching: find.byType(TextField),
  );
  Finder button(String action, int id) =>
      find.byTooltip('$action entry for Doctor $id');
  Future<void> enter(WidgetTester tester, int id, String number) async {
    await tester.tap(button('Add', id));
    // Shorter than the save delay, but hides the last snack bar
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(field(id), number);
    await tester.pump();
    await tester.ensureVisible(button('Save', id));
    await tester.pump();
    await tester.tap(button('Save', id));
    await tester.pump();
  }

  Future<void> waitForSave(WidgetTester tester) async {
    await tester.pump(DoctorListBloc.saveDelay);
    await tester.pumpAndSettle();
  }

  void acceptUpdates() =>
      when(
        () => repository.updateRx(any(), quantity: any(named: 'quantity')),
      ).thenAnswer((invocation) async {
        final old = invocation.positionalArguments.single as RxEntity;
        return Right(rx(old.id, invocation.namedArguments[#quantity] as int));
      });

  testWidgets('adds entries at once and saves them together', (tester) async {
    acceptUpdates();
    await pumpPage(tester);

    await enter(tester, 1, '1');
    await enter(tester, 1, '2');
    expect(find.text('6 Qty.'), findsOneWidget);
    expect(find.byIcon(Icons.sync_rounded), findsOneWidget);
    expect(field(1), findsNothing);
    verifyNever(
      () => repository.updateRx(any(), quantity: any(named: 'quantity')),
    );

    await waitForSave(tester);
    expect(find.text('6 Qty.'), findsOneWidget);
    expect(find.byIcon(Icons.sync_rounded), findsNothing);
    verify(() => repository.updateRx(rx(1, 3), quantity: 6)).called(1);
  });

  testWidgets('creates the first entry of a doctor', (tester) async {
    when(
      () => repository.createRx(
        doctorId: 2,
        quantity: 12,
        date: RxDay.today.date,
      ),
    ).thenAnswer((_) async => Right(rx(5, 12)));
    await pumpPage(tester);

    await enter(tester, 2, '1a2');
    expect(find.text('12 Qty.'), findsOneWidget);
    expect(find.text('15'), findsOneWidget, reason: 'the total');
    await waitForSave(tester);

    expect(find.text('12 Qty.'), findsOneWidget);
    verify(
      () => repository.createRx(
        doctorId: 2,
        quantity: 12,
        date: RxDay.today.date,
      ),
    ).called(1);
  });

  testWidgets('an empty, zero or deleted entry saves nothing', (tester) async {
    await pumpPage(tester);

    await tester.tap(button('Add', 1));
    await tester.pumpAndSettle();
    for (final number in ['', '0']) {
      await tester.enterText(field(1), number);
      await tester.pump();
      await tester.tap(button('Save', 1));
      await waitForSave(tester);
      expect(field(1), findsOneWidget);
    }
    await tester.enterText(field(1), '5');
    await tester.tap(button('Delete', 1));
    await waitForSave(tester);

    expect(field(1), findsNothing);
    expect(find.text('3 Qty.'), findsOneWidget);
    verifyNever(
      () => repository.updateRx(any(), quantity: any(named: 'quantity')),
    );
  });

  testWidgets('steps the number of an entry', (tester) async {
    await pumpPage(tester);
    await tester.tap(button('Add', 1));
    await tester.pumpAndSettle();
    Future<void> step(String action, String expected) async {
      await tester.tap(button(action, 1));
      await tester.pump();
      expect(tester.widget<TextField>(field(1)).controller!.text, expected);
    }

    // Nothing to take off an empty field
    await step('Decrease', '');
    await step('Increase', '1');
    await step('Decrease', '1');
    await tester.enterText(field(1), '9');
    await tester.pump();
    await step('Increase', '10');
    await step('Decrease', '9');
    expect(tester.widget<TextField>(field(1)).focusNode!.hasFocus, isTrue);
  });

  testWidgets('can undo a saved entry', (tester) async {
    acceptUpdates();
    await pumpPage(tester);

    await enter(tester, 1, '5');
    await waitForSave(tester);
    expect(find.text('8 Qty.'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await waitForSave(tester);

    expect(find.text('3 Qty.'), findsOneWidget);
    verify(() => repository.updateRx(rx(1, 8), quantity: 3)).called(1);
  });

  testWidgets('keeps a typed number while scrolling', (tester) async {
    when(() => repository.getDoctors(any())).thenAnswer(
      (_) async => Right(
        DoctorPage(
          doctors: [for (var i = 1; i <= 40; i++) doctor(i)],
          hasNext: false,
        ),
      ),
    );
    await pumpPage(tester);
    await tester.tap(button('Add', 1));
    await tester.pumpAndSettle();
    await tester.enterText(field(1), '7');

    final list = find.byType(CustomScrollView);
    await tester.drag(list, const Offset(0, -2500));
    await tester.pumpAndSettle();
    expect(find.text('Doctor 1').hitTestable(), findsNothing);
    await tester.drag(list, const Offset(0, 2500));
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: field(1), matching: find.text('7')),
      findsOneWidget,
    );
  });

  testWidgets('shows the saved quantity again when saving fails', (
    tester,
  ) async {
    when(() => repository.updateRx(any(), quantity: any(named: 'quantity')))
        .thenAnswer((_) async => const Left(NetworkFailure()));
    await pumpPage(tester);
    when(() => repository.getDayRx(any()))
        .thenAnswer((_) async => const Left(NetworkFailure()));

    await enter(tester, 1, '1');
    await waitForSave(tester);
    expect(find.text('3 Qty.'), findsOneWidget);
    expect(find.text(const NetworkFailure().message), findsOneWidget);

    // The failed change did reach the server, so it isn't added twice
    acceptUpdates();
    when(() => repository.getDayRx(any()))
        .thenAnswer((_) async => Right([rx(1, 4)]));
    await enter(tester, 1, '1');
    await waitForSave(tester);
    expect(find.text('4 Qty.'), findsOneWidget);
    verifyNever(() => repository.updateRx(rx(1, 3), quantity: 5));
  });

  testWidgets('saves to the old day before the day changes', (tester) async {
    acceptUpdates();
    await pumpPage(tester);

    await enter(tester, 1, '1');
    await tester.tap(find.text('Today'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Yesterday').last);
    await tester.pumpAndSettle();
    verifyInOrder([
      () => repository.updateRx(rx(1, 3), quantity: 4),
      () => repository.getDayRx(RxDay.yesterday.date),
    ]);
    await waitForSave(tester);
  });

  testWidgets('changes the day', (tester) async {
    await pumpPage(tester);
    when(() => repository.getDayRx(RxDay.yesterday.date))
        .thenAnswer((_) async => Right([rx(9, 9)]));

    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yesterday').last);
    await tester.pumpAndSettle();

    expect(find.text('9 Qty.'), findsOneWidget);
    verify(() => repository.getDoctors(any())).called(1);
  });

  testWidgets('ignores the response of an older search', (tester) async {
    await pumpPage(tester);
    final slow = Completer<Either<Failure, DoctorPage>>();
    when(() => repository.getDoctors(any())).thenAnswer((invocation) async {
      final params = invocation.positionalArguments.single as QueryParams;
      return params.search == 'slow'
          ? slow.future
          : Right(DoctorPage(doctors: [doctor(5)], hasNext: false));
    });

    for (final search in ['slow', 'fast']) {
      await tester.enterText(find.byType(TextField).first, search);
      await tester.tap(find.byTooltip('Search'));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    slow.complete(Right(DoctorPage(doctors: [doctor(6)], hasNext: false)));
    await tester.pumpAndSettle();

    expect(find.text('Doctor 5'), findsOneWidget);
    expect(find.text('Doctor 6'), findsNothing);
  });

  testWidgets('loads the next page while scrolling', (tester) async {
    when(() => repository.getDoctors(any())).thenAnswer((invocation) async {
      final params = invocation.positionalArguments.single as QueryParams;
      final first = (params.page - 1) * 20 + 1;
      return Right(
        DoctorPage(
          doctors: [for (var i = 0; i < 20; i++) doctor(first + i)],
          hasNext: params.page == 1,
        ),
      );
    });
    await pumpPage(tester);
    verify(() => repository.getDoctors(any())).called(1);

    await tester.scrollUntilVisible(
      find.text('Doctor 40'),
      400,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Doctor 40'), findsOneWidget);
    verify(() => repository.getDoctors(any())).called(1);
  });

  testWidgets('can retry when the list fails', (tester) async {
    when(() => repository.getDoctors(any()))
        .thenAnswer((_) async => const Left(NetworkFailure()));
    await pumpPage(tester);
    expect(find.text(const NetworkFailure().message), findsOneWidget);

    when(() => repository.getDoctors(any())).thenAnswer(
      (_) async => Right(DoctorPage(doctors: [doctor(1)], hasNext: false)),
    );
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Doctor 1'), findsOneWidget);
  });

  testWidgets('keeps the doctor form open when saving fails', (tester) async {
    when(() => repository.createDoctor(any()))
        .thenAnswer((_) async => const Left(ServerFailure('Not allowed')));
    await pumpPage(tester);

    await tester.tap(find.text('Doctor'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'C9');
    await tester.enterText(fields.at(1), 'M9');
    await tester.enterText(fields.at(2), 'New Doctor');
    await tester.ensureVisible(find.text('Save doctor'));
    await tester.tap(find.text('Save doctor'));
    await tester.pumpAndSettle();

    expect(find.text('Not allowed'), findsOneWidget);
    expect(find.text('New Doctor'), findsOneWidget);
    verify(
      () => repository.createDoctor(
        const CreateDoctorParams(
          childId: 'C9',
          masterId: 'M9',
          fullName: 'New Doctor',
        ),
      ),
    ).called(1);
  });

  testWidgets('only an mio can add a doctor', (tester) async {
    await pumpPage(tester, role: 'rm');

    expect(find.text('Doctor'), findsNothing);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    // Fails when something overflows
    await pumpPage(tester);
    await tester.scrollUntilVisible(
      button('Add', 1),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(button('Add', 1));
    await tester.pumpAndSettle();
    await tester.tap(button('Add', 1));
    await tester.pumpAndSettle();
    expect(field(1), findsOneWidget);
  });
}
