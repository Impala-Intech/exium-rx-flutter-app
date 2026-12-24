import 'package:exium_rx_app/features/report/presentation/bloc/colleagues_bloc.dart';
import 'package:exium_rx_app/features/report/presentation/bloc/month_report_bloc.dart';
import 'package:exium_rx_app/features/report/presentation/pages/month_report_page.dart';
import 'package:exium_rx_app/features/zm/presentation/widgets/zm_rm_scope.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The zm's monthly tab: the month report of an rm's mio. Only views; the
/// report can be downloaded.
/// Needs a [MonthReportBloc] that requires a colleague above it.
class ZmMonthlyPage extends StatelessWidget {
  const ZmMonthlyPage({super.key, required this.createColleaguesBloc});

  final ColleaguesBloc Function() createColleaguesBloc;

  @override
  Widget build(BuildContext context) => ZmRmScope(
    createColleaguesBloc: createColleaguesBloc,
    // Keeps the months, but waits for a mio of the new rm
    onRmChanged: (context, _) {
      final bloc = context.read<MonthReportBloc>();
      final filter = bloc.state.filter;
      bloc.add(
        MonthReportRequested(
          filter: MonthReportFilter(
            month: filter.month,
            compareMonth: filter.compareMonth,
          ),
        ),
      );
    },
    builder: (context, scope, intro) => MonthReportPage.colleagues(
      createColleaguesBloc: createColleaguesBloc,
      scope: scope,
      intro: intro,
      canDownload: true,
    ),
  );
}
