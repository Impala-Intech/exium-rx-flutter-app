import 'dart:math' as math;

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/repositories/doctor_repository.dart';

/// Makes the prescriptions of a doctor on one day add up to a quantity, and
/// returns them. After a failure some of them may have changed already.
class SetRxQuantity implements Usecase<List<RxEntity>, SetRxQuantityParams> {
  const SetRxQuantity(this._repository);

  final DoctorRepository _repository;

  @override
  Future<Either<Failure, List<RxEntity>>> call(
    SetRxQuantityParams params,
  ) async {
    final entries = [...params.entries];
    var change = params.quantity - entries.totalQuantity;

    if (change > 0) {
      final index = entries.lastIndexWhere((rx) => rx.isEditable);
      final result = index == -1
          ? await _repository.createRx(
              doctorId: params.doctorId,
              quantity: change,
              date: params.date,
            )
          : await _repository.updateRx(
              entries[index],
              quantity: entries[index].quantity + change,
            );
      return result.map((saved) {
        index == -1 ? entries.add(saved) : entries[index] = saved;
        return entries;
      });
    }

    // Takes it off the newest first
    for (var i = entries.length - 1; i >= 0 && change < 0; i--) {
      final rx = entries[i];
      if (!rx.isEditable) continue;

      final left = math.max(0, rx.quantity + change);
      change += rx.quantity - left;
      // A prescription can't have a quantity of 0
      final failure = left == 0
          ? (await _repository.deleteRx(rx.id)).fold((f) => f, (_) {
              entries.removeAt(i);
              return null;
            })
          : (await _repository.updateRx(rx, quantity: left)).fold((f) => f, (
              saved,
            ) {
              entries[i] = saved;
              return null;
            });
      if (failure != null) return Left(failure);
    }
    return Right(entries);
  }
}

class SetRxQuantityParams extends Equatable {
  final int doctorId;
  final DateTime date;

  /// The prescriptions the doctor has on [date] now.
  final List<RxEntity> entries;

  /// At least the reviewed quantity of [entries].
  final int quantity;

  const SetRxQuantityParams({
    required this.doctorId,
    required this.date,
    required this.entries,
    required this.quantity,
  });

  @override
  List<Object?> get props => [doctorId, date, entries, quantity];
}
