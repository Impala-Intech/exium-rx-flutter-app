import 'dart:io';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:exium_rx_app/core/constants/api_urls.dart';
import 'package:exium_rx_app/core/config/theme/theme_bloc.dart';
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
import 'package:exium_rx_app/features/doctor/domain/usecases/get_monthly_rx.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_doctor.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_rx_history.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/review_rx.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/set_rx_quantity.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/create_doctor_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/doctor_list_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/doctor_picker_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/monthly_rx_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/rx_history_bloc.dart';
import 'package:exium_rx_app/features/profile/presentation/bloc/edit_profile_bloc.dart';
import 'package:exium_rx_app/features/profile/presentation/bloc/profile_image_bloc.dart';
import 'package:exium_rx_app/features/report/data/datasources/report_remote_data_source.dart';
import 'package:exium_rx_app/features/report/data/repositories/report_repository_impl.dart';
import 'package:exium_rx_app/features/report/domain/repositories/report_repository.dart';
import 'package:exium_rx_app/features/report/domain/usecases/get_colleagues.dart';
import 'package:exium_rx_app/features/report/domain/usecases/get_month_report.dart';
import 'package:exium_rx_app/features/report/presentation/bloc/colleagues_bloc.dart';
import 'package:exium_rx_app/features/report/presentation/bloc/month_report_bloc.dart';
import 'package:exium_rx_app/features/rm/data/datasources/rm_remote_data_source.dart';
import 'package:exium_rx_app/features/rm/data/repositories/rm_repository_impl.dart';
import 'package:exium_rx_app/features/rm/domain/repositories/rm_repository.dart';
import 'package:exium_rx_app/features/rm/domain/usecases/get_all_colleague_doctors.dart';
import 'package:exium_rx_app/features/rm/domain/usecases/get_colleague_doctors.dart';
import 'package:exium_rx_app/features/rm/domain/usecases/get_colleague_today.dart';
import 'package:exium_rx_app/features/rm/domain/usecases/get_region_rx.dart';
import 'package:exium_rx_app/features/rm/presentation/bloc/colleague_doctors_bloc.dart';
import 'package:exium_rx_app/features/rm/presentation/bloc/region_rx_bloc.dart';
import 'package:exium_rx_app/features/update/data/datasources/release_remote_data_source.dart';
import 'package:exium_rx_app/features/update/data/repositories/update_repository_impl.dart';
import 'package:exium_rx_app/features/update/domain/repositories/update_repository.dart';
import 'package:exium_rx_app/features/update/domain/usecases/check_for_update.dart';
import 'package:exium_rx_app/features/update/domain/usecases/download_update.dart';
import 'package:exium_rx_app/features/update/domain/usecases/install_update.dart';
import 'package:exium_rx_app/features/update/presentation/bloc/update_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:package_info_plus/package_info_plus.dart';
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
  sl.registerLazySingleton(() => ThemeBloc(prefs: sl()));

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
    () => ProfileImageBloc(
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
  sl.registerLazySingleton(() => CreateDoctor(sl()));
  sl.registerLazySingleton(() => SetRxQuantity(sl()));
  sl.registerFactory(
    () => DoctorListBloc(getDoctors: sl(), getDayRx: sl(), setRxQuantity: sl()),
  );
  sl.registerFactory(() => CreateDoctorBloc(sl()));
  sl.registerLazySingleton(() => GetDoctor(sl()));
  sl.registerLazySingleton(() => ReviewRx(sl()));
  sl.registerFactory(
    () => RxHistoryBloc(getRxHistory: sl(), getDoctor: sl(), reviewRx: sl()),
  );
  sl.registerFactory(() => MonthlyRxBloc(sl()));
  sl.registerFactory(() => DoctorMonthlyRxBloc(sl()));
  sl.registerFactory(() => DoctorPickerBloc(sl()));

  // Report
  sl.registerLazySingleton<ReportRemoteDataSource>(
    () => ReportRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<ReportRepository>(() => ReportRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetColleagues(sl()));
  sl.registerLazySingleton(() => GetMonthReport(sl()));
  sl.registerFactory(() => ColleaguesBloc(sl()));

  // Rm
  sl.registerLazySingleton<RmRemoteDataSource>(
    () => RmRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<RmRepository>(() => RmRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetRegionRx(sl()));
  sl.registerFactory(() => RegionRxBloc(sl()));
  sl.registerLazySingleton(() => GetColleagueDoctors(sl()));
  sl.registerLazySingleton(() => GetAllColleagueDoctors(sl()));
  sl.registerLazySingleton(() => GetColleagueToday(sl()));
  sl.registerFactory(
    () => ColleagueDoctorsBloc(
      getColleagueDoctors: sl(),
      getColleagueToday: sl(),
      reviewRx: sl(),
    ),
  );

  // Update
  final packageInfo = await PackageInfo.fromPlatform();
  sl.registerLazySingleton<ReleaseRemoteDataSource>(
    // Its own Dio: the APK comes from GitHub, which needs neither the API's
    // base URL nor its cookies
    () => ReleaseRemoteDataSourceImpl(
      Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
        ),
      ),
      releasesUrl: '${ApiUrls.baseURL}${ApiUrls.appReleases}',
    ),
  );
  sl.registerLazySingleton<UpdateRepository>(
    () => UpdateRepositoryImpl(
      remote: sl(),
      currentVersion: packageInfo.version,
      // In the app's cache, which the installer may read without a permission
      downloadDirectory: () async =>
          Directory('${(await getTemporaryDirectory()).path}/updates'),
    ),
  );
  sl.registerLazySingleton(() => CheckForUpdate(sl()));
  sl.registerLazySingleton(() => DownloadUpdate(sl()));
  sl.registerLazySingleton(() => InstallUpdate(sl()));
  sl.registerLazySingleton(
    () => UpdateBloc(
      checkForUpdate: sl(),
      downloadUpdate: sl(),
      installUpdate: sl(),
      currentVersion: packageInfo.version,
      canInstall: Platform.isAndroid,
    ),
  );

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
      createMonthReportBloc: (month, {required requiresColleague}) =>
          MonthReportBloc(
            sl(),
            month: month,
            requiresColleague: requiresColleague,
          ),
      createDoctorPickerBloc: () => sl<DoctorPickerBloc>(),
      createRegionRxBloc: () => sl<RegionRxBloc>(),
      createColleagueDoctorsBloc: () => sl<ColleagueDoctorsBloc>(),
      createColleaguesBloc: () => sl<ColleaguesBloc>(),
      loadAllColleagueDoctors: (filter) => sl<GetAllColleagueDoctors>()(filter),
    ),
  );
}
