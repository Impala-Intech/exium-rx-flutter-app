import 'dart:math' as math;

import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/core/widgets/exium_logo.dart';
import 'package:exium_rx_app/core/widgets/gradient_scaffold.dart';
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
import 'package:flutter_bloc/flutter_bloc.dart';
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
    final colors = Theme.of(context).colorScheme;
    final state = context.watch<DoctorListBloc>().state;
    // A new doctor goes into the area of the mio who adds it
    final canAddDoctor = context.select(
      (AuthBloc bloc) => switch (bloc.state) {
        Authenticated(:final user) => user.role == 'mio',
        _ => false,
      },
    );

    return GradientScaffold(
      appBar: AppBar(title: const ExiumLogo(width: 120)),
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
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.sm,
                      AppSpacing.sm,
                      AppSpacing.sm,
                      // Clear of the floating tabs
                      AppSpacing.sm + MediaQuery.paddingOf(context).bottom,
                    ),
                    sliver: DecoratedSliver(
                      decoration: BoxDecoration(
                        // The same as the cards on the other pages
                        color: Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                        border: Border.all(
                          color: colors.outlineVariant.withValues(
                            alpha: colors.outlineVariant.a * 0.6,
                          ),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: colors.shadow.withValues(alpha: 0.08),
                            blurRadius: 32,
                            offset: const Offset(0, 12),
                          ),
                          BoxShadow(
                            color: colors.shadow.withValues(alpha: 0.04),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      sliver: SliverPadding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        sliver: SliverMainAxisGroup(
                          slivers: [
                            SliverToBoxAdapter(
                              child: _Heading(
                                summary: RxSummary(
                                  day: state.day,
                                  quantity: state.totalQuantity,
                                  doctors: state.doctorsWithRx,
                                ),
                                onAddDoctor: canAddDoctor
                                    ? () => _addDoctor(context)
                                    : null,
                              ),
                            ),
                            DecoratedSliver(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.sm,
                                ),
                                border: Border.all(
                                  color: colors.outlineVariant,
                                ),
                              ),
                              sliver: SliverMainAxisGroup(
                                slivers: [
                                  SliverToBoxAdapter(
                                    child: DoctorTableHeader(
                                      day: state.day,
                                      onDayChanged: (day) =>
                                          _changeDay(context, day),
                                    ),
                                  ),
                                  _rows(context, state),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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
      return SliverToBoxAdapter(
        child: ListFailed(
          message: state.message ?? '',
          onRetry: () => bloc.add(const DoctorListRequested()),
        ),
      );
    }
    if (doctors.isEmpty) {
      return SliverToBoxAdapter(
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
          onOpen: () => showDoctorSheet<void>(
            context,
            title: doctor.fullName,
            child: DoctorDetails(doctor: doctor),
          ),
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Exium Rx Generation', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Overview of listed doctors with Rx Entries',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          summary,
          const SizedBox(height: AppSpacing.md),
          const DoctorSearchField(),
          if (onAddDoctor != null) ...[
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: onAddDoctor,
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.onSurface,
                backgroundColor: colors.surface,
                minimumSize: const Size(double.infinity, 44),
                shape: const StadiumBorder(),
                side: BorderSide(color: colors.secondary),
              ),
              icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
              label: const Text('Doctor'),
            ),
          ],
        ],
      ),
    );
  }
}
