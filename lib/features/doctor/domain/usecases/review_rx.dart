import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/repositories/doctor_repository.dart';

/// Approves or disapproves prescriptions: all of them, or none when it fails.
/// Returns them with their new status.
class ReviewRx implements Usecase<List<RxEntity>, ReviewRxParams> {
  const ReviewRx(this._repository);

  final DoctorRepository _repository;

  @override
  Future<Either<Failure, List<RxEntity>>> call(ReviewRxParams params) =>
      _repository.setRxStatus(params.ids, params.status);
}

class ReviewRxParams extends Equatable {
  final List<int> ids;
  final RxStatus status;

  const ReviewRxParams({required this.ids, required this.status});

  @override
  List<Object?> get props => [ids, status];
}
