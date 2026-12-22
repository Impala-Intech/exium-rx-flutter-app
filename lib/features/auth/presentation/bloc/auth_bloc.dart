import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/auth/domain/entity/user_entity.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/login.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/logout.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/restore_session.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// The session of the whole app. The router follows its state.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required this._login,
    required this._restoreSession,
    required this._logout,
    required Stream<void> onSessionExpired,
  }) : super(const AuthInitial()) {
    on<AuthStarted>(_onStarted);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthUserChanged>(_onUserChanged);
    on<_AuthSessionExpired>(_onSessionExpired);

    _sessionExpiredSubscription = onSessionExpired.listen(
      (_) => add(const _AuthSessionExpired()),
    );
  }

  final Login _login;
  final RestoreSession _restoreSession;
  final Logout _logout;
  late final StreamSubscription<void> _sessionExpiredSubscription;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(const AuthInitial());

    final result = await _restoreSession(NoParams());
    emit(
      result.fold(
        (failure) => failure is SessionExpiredFailure
            ? const Unauthenticated()
            : AuthRestoreFailed(failure.message),
        Authenticated.new,
      ),
    );
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthLoginInProgress) return;
    emit(const AuthLoginInProgress());

    final result = await _login(
      LoginParams(username: event.username, password: event.password),
    );
    emit(
      result.fold(
        (failure) => Unauthenticated(failure.message),
        Authenticated.new,
      ),
    );
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _logout(NoParams());
    emit(
      result.fold(
        (failure) => Unauthenticated(failure.message),
        (_) => const Unauthenticated(),
      ),
    );
  }

  void _onUserChanged(AuthUserChanged event, Emitter<AuthState> emit) {
    if (state is! Authenticated) return;
    emit(Authenticated(event.user));
  }

  void _onSessionExpired(_AuthSessionExpired event, Emitter<AuthState> emit) {
    if (state is! Authenticated) return;
    emit(Unauthenticated(const SessionExpiredFailure().message));
  }

  @override
  Future<void> close() async {
    await _sessionExpiredSubscription.cancel();
    return super.close();
  }
}
