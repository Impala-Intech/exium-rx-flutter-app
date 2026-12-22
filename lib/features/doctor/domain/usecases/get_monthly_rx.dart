import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_totals.dart';
import 'package:exium_rx_app/features/doctor/domain/repositories/doctor_repository.dart';

/// The months of this year up to the current one, newest first. Of the doctor
/// with the given id, or of all doctors when it is null.
class GetMonthlyRx implements Usecase<List<MonthRx>, int?> {
  const GetMonthlyRx(this._repository);

  final DoctorRepository _repository;

  @override
  Future<Either<Failure, List<MonthRx>>> call(int? doctorId) async {
    final now = DateTime.now();
    final result = await _repository.getMonthlyRx(
      year: now.year,
      doctorId: doctorId,
    );
    return result.map(
      (months) =>
          months.where((month) => !month.month.isAfter(now)).toList()
            ..sort((a, b) => b.month.compareTo(a.month)),
    );
  }
}
