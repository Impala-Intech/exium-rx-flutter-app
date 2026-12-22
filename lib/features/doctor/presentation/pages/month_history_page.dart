import 'package:exium_rx_app/features/doctor/presentation/bloc/month_doctors_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/list_status.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/rx_count_table.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/table_layout.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The Rx count of each doctor in one month.
/// Needs a [MonthDoctorsBloc] above it.
class MonthHistoryPage extends StatelessWidget {
  const MonthHistoryPage({super.key});

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<MonthDoctorsBloc>()
      ..add(const MonthDoctorsRequested());
    await bloc.stream.firstWhere(
      (state) => state.status != MonthDoctorsStatus.loading,
      orElse: () => bloc.state,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<MonthDoctorsBloc>();

    return TablePage(
      onRefresh: () => _refresh(context),
      heading: PageHeading(
        title: MaterialLocalizations.of(context).formatMonthYear(bloc.month),
        subtitle: 'Total Rx of each doctor in this month',
      ),
      header: const RxCountHeader(label: 'Doctor Name'),
      rows: _rows(bloc),
    );
  }

  Widget _rows(MonthDoctorsBloc bloc) {
    final state = bloc.state;
    final doctors = state.doctors;
    if (state.status == MonthDoctorsStatus.failed) {
      return SliverToBoxAdapter(
        child: ListFailed(
          message: state.message ?? '',
          onRetry: () => bloc.add(const MonthDoctorsRequested()),
        ),
      );
    }
    if (doctors.isEmpty) {
      return SliverToBoxAdapter(
        child: state.status == MonthDoctorsStatus.loading
            ? const ListLoading()
            : const ListMessage('There are no Rx entries in this month'),
      );
    }

    final hasFooter =
        state.hasNext && state.status == MonthDoctorsStatus.loaded;
    void loadNextPage() => bloc.add(const MonthDoctorsNextPageRequested());
    return SliverList.builder(
      itemCount: doctors.length + (hasFooter ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < doctors.length) {
          final doctor = doctors[index];
          return RxCountRow(
            number: index + 1,
            label: doctor.doctorName,
            quantity: doctor.quantity,
          );
        }
        return state.nextPageFailed
            ? ListFailed(
                message: "Couldn't load more doctors",
                onRetry: loadNextPage,
              )
            : NextPageLoader(
                key: ValueKey(state.page),
                onVisible: loadNextPage,
              );
      },
    );
  }
}
