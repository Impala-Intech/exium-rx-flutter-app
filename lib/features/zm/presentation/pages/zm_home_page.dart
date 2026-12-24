import 'package:dartz/dartz.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/features/report/presentation/bloc/colleagues_bloc.dart';
import 'package:exium_rx_app/features/rm/domain/entity/colleague_doctor.dart';
import 'package:exium_rx_app/features/rm/domain/entity/region_rx.dart';
import 'package:exium_rx_app/features/rm/presentation/bloc/colleague_doctors_bloc.dart';
import 'package:exium_rx_app/features/rm/presentation/pages/rm_home_page.dart';
import 'package:exium_rx_app/features/zm/presentation/widgets/zm_rm_scope.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The zm's home tab: their profile, then the report of an rm's mio, as an
/// rm sees it. Only views; the report can be downloaded.
class ZmHomePage extends StatelessWidget {
  const ZmHomePage({
    super.key,
    required this.createColleaguesBloc,
    required this.createColleagueDoctorsBloc,
    required this.loadAllDoctors,
  });

  final ColleaguesBloc Function() createColleaguesBloc;
  final ColleagueDoctorsBloc Function() createColleagueDoctorsBloc;
  final Future<Either<Failure, List<ColleagueDoctor>>> Function(
    RegionRxFilter filter,
  )
  loadAllDoctors;

  @override
  Widget build(BuildContext context) => ZmRmScope(
    createColleaguesBloc: createColleaguesBloc,
    showProfile: true,
    builder: (context, scope, intro) => BlocProvider(
      // A new report for each rm, without the colleague of the last one
      key: ValueKey(scope.rm?.userId),
      create: (_) => createColleagueDoctorsBloc(),
      child: RmHomePage(
        createColleaguesBloc: createColleaguesBloc,
        scope: scope,
        intro: intro,
        loadAllDoctors: loadAllDoctors,
      ),
    ),
  );
}
