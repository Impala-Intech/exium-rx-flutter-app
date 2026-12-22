import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/report/domain/entity/colleague.dart';
import 'package:exium_rx_app/features/report/domain/repositories/report_repository.dart';

class GetColleagues implements Usecase<List<Colleague>, NoParams> {
  const GetColleagues(this._repository);

  final ReportRepository _repository;

  @override
  Future<Either<Failure, List<Colleague>>> call(NoParams params) =>
      _repository.getColleagues();
}
