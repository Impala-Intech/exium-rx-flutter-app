import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/list_status.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/table_layout.dart';
import 'package:exium_rx_app/features/rm/domain/entity/colleague_doctor.dart';
import 'package:exium_rx_app/features/rm/presentation/bloc/colleague_doctors_bloc.dart';
import 'package:material_ui/material_ui.dart';

const _quantityWidth = 112.0;

class ColleagueDoctorsHeader extends StatelessWidget {
  const ColleagueDoctorsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(fontWeight: FontWeight.w600);

    return TableCells(
      number: Text('#', style: style),
      main: Text('Doctor', style: style),
      others: [
        (
          width: _quantityWidth,
          child: Text('Total Rx', textAlign: TextAlign.center, style: style),
        ),
      ],
    );
  }
}

/// A doctor with their total and how many entries make it up.
class ColleagueDoctorRow extends StatelessWidget {
  const ColleagueDoctorRow({
    super.key,
    required this.number,
    required this.doctor,
    required this.onOpen,
  });

  final int number;
  final ColleagueDoctor doctor;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;
    final bold = text.bodyMedium?.copyWith(fontWeight: FontWeight.w600);
    final muted = text.bodySmall?.copyWith(color: colors.onSurfaceVariant);
    final details = [?doctor.masterId, ?doctor.areaName].join(' · ');
    final entries = doctor.entries == 1
        ? '1 entry'
        : '${doctor.entries} entries';

    final row = DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: TableCells(
        number: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('$number', style: text.bodyMedium),
        ),
        main: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(doctor.doctorName, style: bold),
                  if (details.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(details, style: muted),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: colors.onSurfaceVariant,
            ),
          ],
        ),
        others: [
          (
            width: _quantityWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${doctor.quantity} Qty.',
                  textAlign: TextAlign.center,
                  style: doctor.quantity == 0
                      ? bold?.copyWith(color: colors.onSurfaceVariant)
                      : bold,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(entries, textAlign: TextAlign.center, style: muted),
              ],
            ),
          ),
        ],
      ),
    );

    return Semantics(
      button: true,
      // Its own material, because the card would cover the ink
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(onTap: onOpen, child: row),
      ),
    );
  }
}

/// A sliver with the rows of a [ColleagueDoctorsBloc]'s doctors, or why there
/// are none. Loads the next page when the end is scrolled into view.
class ColleagueDoctorsRows extends StatelessWidget {
  const ColleagueDoctorsRows({
    super.key,
    required this.state,
    required this.emptyMessage,
    required this.onRetry,
    required this.onNextPage,
    required this.onOpen,
  });

  final ColleagueDoctorsState state;

  /// Shown when there are no doctors.
  final String emptyMessage;
  final VoidCallback onRetry;
  final VoidCallback onNextPage;
  final ValueChanged<ColleagueDoctor> onOpen;

  @override
  Widget build(BuildContext context) {
    final doctors = state.doctors;
    if (state.status == ColleagueDoctorsStatus.failed) {
      return SliverTableStatus(
        child: ListFailed(message: state.message ?? '', onRetry: onRetry),
      );
    }
    if (doctors.isEmpty) {
      return SliverTableStatus(
        child: state.status == ColleagueDoctorsStatus.loading
            ? const ListLoading()
            : ListMessage(emptyMessage),
      );
    }

    final hasFooter =
        state.hasNext && state.status == ColleagueDoctorsStatus.loaded;
    return SliverList.builder(
      itemCount: doctors.length + (hasFooter ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < doctors.length) {
          final doctor = doctors[index];
          return ColleagueDoctorRow(
            number: index + 1,
            doctor: doctor,
            onOpen: () => onOpen(doctor),
          );
        }
        return state.nextPageFailed
            ? ListFailed(
                message: "Couldn't load more doctors",
                onRetry: onNextPage,
              )
            : NextPageLoader(key: ValueKey(state.page), onVisible: onNextPage);
      },
    );
  }
}

/// How many doctors match the filter, on all pages.
class ColleagueDoctorsCount extends StatelessWidget {
  const ColleagueDoctorsCount(this.count, {super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      count == 1 ? '1 doctor' : '$count doctors',
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
