import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/router/router.dart';
import 'package:exium_rx_app/features/auth/domain/entity/user_entity.dart';
import 'package:exium_rx_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/login.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/logout.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/reset_password.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/restore_session.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:exium_rx_app/features/auth/presentation/cubit/reset_password_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

const user = UserEntity(userId: 'U00001', role: 'mio', fullName: 'Test User');

void main() {
  late MockAuthRepository repository;
  late StreamController<void> sessionExpired;

  setUp(() {
    repository = MockAuthRepository();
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
      createResetPasswordCubit: () =>
          ResetPasswordCubit(ResetPassword(repository)),
    );
    addTearDown(() {
      router.dispose();
      bloc.close();
    });

    bloc.add(const AuthStarted());
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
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
    expect(find.text('Test User'), findsOneWidget);
    verify(() => repository.login(username: 'U00001', password: ' secret '))
        .called(1);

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

    expect(find.text('Test User'), findsOneWidget);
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
}
