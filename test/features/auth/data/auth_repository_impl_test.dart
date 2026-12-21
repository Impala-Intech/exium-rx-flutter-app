import 'package:exium_rx_app/core/error/expections.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:exium_rx_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:exium_rx_app/features/auth/data/models/user_model.dart';
import 'package:exium_rx_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRemote extends Mock implements AuthRemoteDataSource {}

class MockLocal extends Mock implements AuthLocalDataSource {}

void main() {
  late MockRemote remote;
  late MockLocal local;
  late AuthRepositoryImpl repository;

  setUp(() {
    remote = MockRemote();
    local = MockLocal();
    repository = AuthRepositoryImpl(
      remote: remote,
      local: local,
      onSessionExpired: const Stream.empty(),
    );
  });

  test('login turns a wrong password into a failure', () async {
    when(() => remote.login(username: 'u', password: 'p'))
        .thenThrow(const InvalidCredentialException());

    final result = await repository.login(username: 'u', password: 'p');

    expect(
      result.fold((f) => f, (_) => null),
      const InvalidCredentialFailure(),
    );
  });

  test('logout clears the session when the API is unreachable', () async {
    when(() => remote.logout()).thenThrow(const NetworkException());
    when(() => local.clearSession()).thenAnswer((_) async {});

    expect((await repository.logout()).isRight(), isTrue);
    verify(() => local.clearSession()).called(1);
  });

  test('UserModel reads a user with and without information', () {
    final json = <String, dynamic>{'user_id': 'U00001', 'role': 'mio'};

    expect(
      UserModel.fromJson({...json, 'user_information': null}).fullName,
      isNull,
    );
    expect(
      UserModel.fromJson({
        ...json,
        'user_information': {'full_name': 'Test User', 'designation': 'MIO'},
      }).fullName,
      'Test User',
    );
  });
}
