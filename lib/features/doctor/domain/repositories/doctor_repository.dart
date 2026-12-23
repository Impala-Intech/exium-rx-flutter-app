import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_totals.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/create_doctor.dart';

abstract class DoctorRepository {
  /// The doctors the user has access to, by name.
  Future<Either<Failure, DoctorPage>> getDoctors(QueryParams params);

  Future<Either<Failure, DoctorEntity>> getDoctor(int id);

  /// All prescriptions on [date], oldest first.
  Future<Either<Failure, List<RxEntity>>> getDayRx(DateTime date);

  /// The prescriptions of the doctors the user has access to, newest first.
  Future<Either<Failure, RxPage>> getRxHistory(QueryParams params);

  /// The total of each month of [year], of one doctor or of all the user has
  /// access to.
  Future<Either<Failure, List<MonthRx>>> getMonthlyRx({
    required int year,
    int? doctorId,
  });

  Future<Either<Failure, Unit>> createDoctor(CreateDoctorParams params);

  Future<Either<Failure, RxEntity>> createRx({
    required int doctorId,
    required int quantity,
    required DateTime date,
  });

  Future<Either<Failure, RxEntity>> updateRx(
    RxEntity rx, {
    required int quantity,
  });

  Future<Either<Failure, Unit>> deleteRx(int id);

  /// Approves or disapproves all of [ids], or none, and returns them.
  Future<Either<Failure, List<RxEntity>>> setRxStatus(
    List<int> ids,
    RxStatus status,
  );
}
