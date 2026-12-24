import 'dart:async';
import 'dart:math' as math;

import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/core/router/router.dart';
import 'package:exium_rx_app/core/widgets/gradient_scaffold.dart';
import 'package:exium_rx_app/core/widgets/main_app_bar.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_day.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/create_doctor_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/doctor_list_bloc.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/doctor_details.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/doctor_form.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/doctor_search_field.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/doctor_sheet.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/doctor_table.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/list_status.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/rx_summary.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/table_layout.dart';
import 'package:exium_rx_app/features/profile/presentation/widgets/user_info_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The home tab: the doctors with their prescription quantity, like the web's
/// mio home page.
/// Needs a [DoctorListBloc] above it.
class DoctorListPage extends StatelessWidget {
  const DoctorListPage({super.key, required this.createDoctorBloc});

  final CreateDoctorBloc Function() createDoctorBloc;

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<DoctorListBloc>()
      ..add(const DoctorListRequested());
    await bloc.stream.firstWhere(
      (state) => state.status != DoctorListStatus.loading,
      orElse: () => bloc.state,
    );
  }

  Future<void> _addDoctor(BuildContext context) async {
    final saved = await showDoctorSheet<bool>(
      context,
      title: 'Add doctor',
      child: BlocProvider(
        create: (_) => createDoctorBloc(),
        child: const DoctorForm(),
      ),
    );
    if (saved != true || !context.mounted) return;

    context.read<DoctorListBloc>().add(const DoctorListRequested());
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Doctor saved')));
  }

  Future<void> _openDoctor(BuildContext context, DoctorEntity doctor) async {
    final openRxHistory = await showDoctorSheet<bool>(
      context,
      title: doctor.fullName,
      child: Builder(
        builder: (context) => DoctorDetails(
          doctor: doctor,
          onOpenRxHistory: () => Navigator.pop(context, true),
        ),
      ),
    );
    if (openRxHistory != true || !context.mounted) return;

    // Its undo is for this page
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    unawaited(context.push(AppRoutes.doctorRxHistory(doctor), extra: doctor));
  }

  void _addEntry(BuildContext context, DoctorEntity doctor, int added) {
    final bloc = context.read<DoctorListBloc>();
    void change(int by) {
      if (bloc.isClosed) return;
      final quantity = bloc.state.quantityOf(doctor.id);
      if (quantity == null) return;
      bloc.add(
        DoctorListQuantityChanged(
          doctorId: doctor.id,
          quantity: math.max(0, quantity + by),
        ),
      );
    }

    change(added);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Adding $added for ${doctor.fullName}'),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => change(-added),
          ),
        ),
      );
  }

  void _changeDay(BuildContext context, RxDay day) {
    // Its undo is for the other day
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    context.read<DoctorListBloc>().add(DoctorListDayChanged(day));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DoctorListBloc>().state;
    // A new doctor goes into the area of the mio who adds it
    final canAddDoctor = context.select(
      (AuthBloc bloc) => switch (bloc.state) {
        Authenticated(:final user) => user.isMio,
        _ => false,
      },
    );

    return GradientScaffold(
      appBar: const MainAppBar(),
      body: BlocListener<DoctorListBloc, DoctorListState>(
        listenWhen: (previous, current) =>
            current.saveError != previous.saveError,
        listener: (context, state) => ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.saveError!.message))),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: RefreshIndicator(
              onRefresh: () => _refresh(context),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverTableCard(
                    heading: _Heading(
                      summary: RxSummary(
                        day: state.day,
                        quantity: state.totalQuantity,
                        doctors: state.doctorsWithRx,
                      ),
                      onAddDoctor: canAddDoctor
                          ? () => _addDoctor(context)
                          : null,
                    ),
                    header: DoctorTableHeader(
                      day: state.day,
                      onDayChanged: (day) => _changeDay(context, day),
                    ),
                    rows: _rows(context, state),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _rows(BuildContext context, DoctorListState state) {
    final bloc = context.read<DoctorListBloc>();
    final doctors = state.doctors;
    if (state.status == DoctorListStatus.failed) {
      return SliverTableStatus(
        child: ListFailed(
          message: state.message ?? '',
          onRetry: () => bloc.add(const DoctorListRequested()),
        ),
      );
    }
    if (doctors.isEmpty) {
      return SliverTableStatus(
        child: state.status == DoctorListStatus.loading
            ? const ListLoading()
            : ListMessage(
                state.search.isEmpty
                    ? 'There are no doctors in your area yet'
                    : 'No doctors match "${state.search}"',
              ),
      );
    }

    final hasFooter = state.hasNext && state.status == DoctorListStatus.loaded;
    void loadNextPage() => bloc.add(const DoctorListNextPageRequested());
    return SliverList.builder(
      itemCount: doctors.length + (hasFooter ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == doctors.length) {
          return state.nextPageFailed
              ? ListFailed(
                  message: "Couldn't load more doctors",
                  onRetry: loadNextPage,
                )
              : NextPageLoader(
                  key: ValueKey(state.page),
                  onVisible: loadNextPage,
                );
        }
        final doctor = doctors[index];
        return DoctorTableRow(
          // The field belongs to the doctor, not to the place in the list
          key: ValueKey(doctor.id),
          number: index + 1,
          doctor: doctor,
          day: state.day,
          quantity: state.quantityOf(doctor.id),
          isSaving: state.drafts.containsKey(doctor.id),
          onOpen: () => _openDoctor(context, doctor),
          onEntryAdded: (added) => _addEntry(context, doctor, added),
        );
      },
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.summary, required this.onAddDoctor});

  final Widget summary;

  /// Null hides the button.
  final VoidCallback? onAddDoctor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeading(
          title: 'Exium Rx Generation',
          subtitle: 'Overview of listed doctors with Rx Entries',
        ),
        const SizedBox(height: AppSpacing.md),
        const UserInfoCard(),
        const SizedBox(height: AppSpacing.md),
        summary,
        const SizedBox(height: AppSpacing.md),
        DoctorSearchField(
          onSearched: (search) =>
              context.read<DoctorListBloc>().add(DoctorListSearched(search)),
        ),
        if (onAddDoctor != null) ...[
          const SizedBox(height: AppSpacing.sm),
          FilledButton.icon(
            onPressed: onAddDoctor,
            style: FilledButton.styleFrom(
              foregroundColor: colors.onSecondary,
              backgroundColor: colors.secondary,
              minimumSize: const Size(double.infinity, 44),
              shape: const StadiumBorder(),
            ),
            icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
            label: const Text('Doctor'),
          ),
        ],
      ],
    );
  }
}
