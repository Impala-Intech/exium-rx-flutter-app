import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_day.dart';
import 'package:exium_rx_app/features/report/domain/entity/colleague.dart';
import 'package:exium_rx_app/features/rm/domain/entity/colleague_doctor.dart';
import 'package:exium_rx_app/features/rm/domain/entity/region_rx.dart';
import 'package:exium_rx_app/features/rm/domain/usecases/get_all_colleague_doctors.dart';

/// Today's counts of one colleague, whatever the status of the entries, like
/// those on the mio's own home page.
class GetColleagueToday implements Usecase<ColleagueToday, Colleague> {
  const GetColleagueToday(this._getAllDoctors);

  final GetAllColleagueDoctors _getAllDoctors;

  @override
  Future<Either<Failure, ColleagueToday>> call(Colleague colleague) async {
    final today = RxDay.today.date;
    final result = await _getAllDoctors(
      RegionRxFilter(
        from: today,
        to: today,
        colleague: ColleagueChoice.one(colleague),
      ),
    );
    return result.map(
      (doctors) => ColleagueToday(
        quantity: doctors.fold(0, (sum, doctor) => sum + doctor.quantity),
        doctors: doctors.where((doctor) => doctor.quantity > 0).length,
      ),
    );
  }
}
