import 'package:dartz/dartz.dart' hide State;
import 'package:exium_rx_app/core/config/theme/theme.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/auth/domain/entity/user_entity.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_doctor.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_rx_history.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/review_rx.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/rx_history_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/pages/rx_history_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'doctor_list_page_test.dart'
    show MockAuthBloc, MockDoctorRepository, doctor, profileImageBloc;

RxEntity entry(int id, int day) => RxEntity(
  id: id,
  doctorId: 1,
  doctorName: 'Doctor 1',
  quantity: id,
  time: DateTime.utc(2026, 12, day),
  status: RxStatus.pending,
);

void main() {
  late MockDoctorRepository repository;

  setUpAll(() {
    registerFallbackValue(const QueryParams(page: 1, size: 1));
  });

  setUp(() {
    repository = MockDoctorRepository();
    when(() => repository.getDoctor(1))
        .thenAnswer((_) async => Right(doctor(1)));
    when(() => repository.getRxHistory(any())).thenAnswer(
      (_) async => Right(
        RxPage(
          entries: [entry(1, 22), entry(2, 21), entry(3, 20)],
          hasNext: false,
        ),
      ),
    );
  });

  Future<void> pumpPage(WidgetTester tester) async {
    final auth = MockAuthBloc();
    when(() => auth.state)
        .thenReturn(const Authenticated(UserEntity(userId: 'U1', role: 'rm')));
    when(() => auth.stream).thenAnswer((_) => const Stream.empty());
    final bloc = RxHistoryBloc(
      getRxHistory: GetRxHistory(repository),
      getDoctor: GetDoctor(repository),
      reviewRx: ReviewRx(repository),
    )..add(const RxHistoryRequested(filter: RxHistoryFilter(doctorId: 1)));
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
          home: const RxHistoryPage(doctorName: 'Doctor 1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('selecting a row shows the review bar', (tester) async {
    await pumpPage(tester);
    expect(find.text('1 Qty.'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).at(1));
    await tester.pumpAndSettle();

    expect(find.text('1 selected'), findsOneWidget);
  });

  testWidgets('select all selects every pending row', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    expect(find.text('3 selected'), findsOneWidget);
  });
}
