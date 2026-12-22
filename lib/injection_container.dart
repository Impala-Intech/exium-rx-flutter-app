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
import 'package:exium_rx_app/features/auth/domain/usecases/profile_image.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/restore_session.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/update_profile.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/reset_password_bloc.dart';
import 'package:exium_rx_app/features/doctor/data/datasources/doctor_remote_data_source.dart';
import 'package:exium_rx_app/features/doctor/data/repositories/doctor_repository_impl.dart';
import 'package:exium_rx_app/features/doctor/domain/repositories/doctor_repository.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/create_doctor.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_day_rx.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_doctors.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_doctors_rx.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_monthly_rx.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_rx_history.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/set_rx_quantity.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/create_doctor_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/doctor_list_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/doctor_picker_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/month_doctors_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/monthly_rx_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/rx_history_bloc.dart';
import 'package:exium_rx_app/features/profile/presentation/bloc/edit_profile_bloc.dart';
import 'package:exium_rx_app/features/profile/presentation/bloc/profile_image_cubit.dart';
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
  sl.registerFactory(() => ResetPasswordBloc(sl()));
  sl.registerLazySingleton(() => UpdateProfile(sl()));
  sl.registerFactory(() => EditProfileBloc(sl()));
  sl.registerLazySingleton(() => GetProfileImage(sl()));
  sl.registerLazySingleton(() => UploadProfileImage(sl()));
  sl.registerLazySingleton(() => RemoveProfileImage(sl()));
  sl.registerLazySingleton(
    () => ProfileImageCubit(
      getImage: sl(),
      uploadImage: sl(),
      removeImage: sl(),
      authBloc: sl(),
    ),
  );

  // Doctor
  sl.registerLazySingleton<DoctorRemoteDataSource>(
    () => DoctorRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<DoctorRepository>(() => DoctorRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetDoctors(sl()));
  sl.registerLazySingleton(() => GetDayRx(sl()));
  sl.registerLazySingleton(() => GetRxHistory(sl()));
  sl.registerLazySingleton(() => GetMonthlyRx(sl()));
  sl.registerLazySingleton(() => GetDoctorsRx(sl()));
  sl.registerLazySingleton(() => CreateDoctor(sl()));
  sl.registerLazySingleton(() => SetRxQuantity(sl()));
  sl.registerFactory(
    () => DoctorListBloc(getDoctors: sl(), getDayRx: sl(), setRxQuantity: sl()),
  );
  sl.registerFactory(() => CreateDoctorBloc(sl()));
  sl.registerFactory(() => RxHistoryBloc(sl()));
  sl.registerFactory(() => MonthlyRxBloc(sl()));
  sl.registerFactory(() => DoctorMonthlyRxBloc(sl()));
  sl.registerFactoryParam<MonthDoctorsBloc, DateTime, void>(
    (month, _) => MonthDoctorsBloc(sl(), month: month),
  );
  sl.registerFactory(() => DoctorPickerBloc(sl()));

  // Router
  sl.registerLazySingleton(
    () => AppRouter(
      authBloc: sl(),
      createResetPasswordBloc: () => sl<ResetPasswordBloc>(),
      createEditProfileBloc: () => sl<EditProfileBloc>(),
      createDoctorListBloc: () => sl<DoctorListBloc>(),
      createDoctorBloc: () => sl<CreateDoctorBloc>(),
      createRxHistoryBloc: () => sl<RxHistoryBloc>(),
      createMonthlyRxBloc: () => sl<MonthlyRxBloc>(),
      createDoctorMonthlyRxBloc: () => sl<DoctorMonthlyRxBloc>(),
      createMonthDoctorsBloc: (month) => sl<MonthDoctorsBloc>(param1: month),
      createDoctorPickerBloc: () => sl<DoctorPickerBloc>(),
    ),
  );
}
