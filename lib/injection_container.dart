import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:exium_rx_app/core/config/theme/theme_cubit.dart';
import 'package:exium_rx_app/core/network/api_client.dart';
import 'package:exium_rx_app/core/router/router.dart';
import 'package:exium_rx_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:exium_rx_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:exium_rx_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:exium_rx_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/login.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/logout.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/reset_password.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/restore_session.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:exium_rx_app/features/auth/presentation/cubit/reset_password_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Core
  final supportDir = await getApplicationSupportDirectory();
  sl.registerSingleton<CookieJar>(
    PersistCookieJar(storage: FileStorage('${supportDir.path}/cookies/')),
  );
  sl.registerSingleton(await SharedPreferences.getInstance());
  sl.registerSingleton(ApiClient(cookieJar: sl()));
  sl.registerSingleton<Dio>(sl<ApiClient>().dio);
  sl.registerLazySingleton(() => ThemeCubit(prefs: sl()));

  // Auth
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remote: sl(),
      local: sl(),
      onSessionExpired: sl<ApiClient>().authInterceptor.onSessionExpired,
    ),
  );
  sl.registerLazySingleton(() => Login(sl()));
  sl.registerLazySingleton(() => RestoreSession(sl()));
  sl.registerLazySingleton(() => Logout(sl()));
  sl.registerLazySingleton(() => ResetPassword(sl()));
  sl.registerLazySingleton(
    () => AuthBloc(
      login: sl(),
      restoreSession: sl(),
      logout: sl(),
      onSessionExpired: sl<AuthRepository>().onSessionExpired,
    ),
  );
  sl.registerFactory(() => ResetPasswordCubit(sl()));

  // Router
  sl.registerLazySingleton(
    () => AppRouter(
      authBloc: sl(),
      createResetPasswordCubit: () => sl<ResetPasswordCubit>(),
    ),
  );
}
