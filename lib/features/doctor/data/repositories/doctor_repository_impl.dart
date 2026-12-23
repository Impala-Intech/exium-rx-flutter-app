import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/error/guard.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/doctor/data/datasources/doctor_remote_data_source.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_totals.dart';
import 'package:exium_rx_app/features/doctor/domain/repositories/doctor_repository.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/create_doctor.dart';

class DoctorRepositoryImpl implements DoctorRepository {
  const DoctorRepositoryImpl(this._remote);

  final DoctorRemoteDataSource _remote;

  @override
  Future<Either<Failure, DoctorPage>> getDoctors(QueryParams params) =>
      guard(() => _remote.getDoctors(params));

  @override
  Future<Either<Failure, DoctorEntity>> getDoctor(int id) =>
      guard(() => _remote.getDoctor(id));

  @override
  Future<Either<Failure, List<RxEntity>>> getDayRx(DateTime date) =>
      guard(() => _remote.getDayRx(date));

  @override
  Future<Either<Failure, RxPage>> getRxHistory(QueryParams params) =>
      guard(() => _remote.getRxHistory(params));

  @override
  Future<Either<Failure, List<MonthRx>>> getMonthlyRx({
    required int year,
    int? doctorId,
  }) => guard(() => _remote.getMonthlyRx(year: year, doctorId: doctorId));

  @override
  Future<Either<Failure, Unit>> createDoctor(CreateDoctorParams params) =>
      guard(() async {
        await _remote.createDoctor(params);
        return unit;
      });

  @override
  Future<Either<Failure, RxEntity>> createRx({
    required int doctorId,
    required int quantity,
    required DateTime date,
  }) => guard(
    () => _remote.createRx(doctorId: doctorId, quantity: quantity, date: date),
  );

  @override
  Future<Either<Failure, RxEntity>> updateRx(
    RxEntity rx, {
    required int quantity,
  }) => guard(() => _remote.updateRx(rx, quantity: quantity));

  @override
  Future<Either<Failure, Unit>> deleteRx(int id) => guard(() async {
    await _remote.deleteRx(id);
    return unit;
  });

  @override
  Future<Either<Failure, List<RxEntity>>> setRxStatus(
    List<int> ids,
    RxStatus status,
  ) => guard(() => _remote.setRxStatus(ids, status));
}
