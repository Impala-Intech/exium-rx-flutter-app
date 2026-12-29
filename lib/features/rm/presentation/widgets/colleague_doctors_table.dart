import 'package:exium_rx_app/core/config/theme/app_colors.dart';
import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/list_status.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/rx_table.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/table_layout.dart';
import 'package:exium_rx_app/features/rm/domain/entity/colleague_doctor.dart';
import 'package:exium_rx_app/features/rm/presentation/bloc/colleague_doctors_bloc.dart';
import 'package:material_ui/material_ui.dart';

const _quantityWidth = 112.0;

class ColleagueDoctorsHeader extends StatelessWidget {
  const ColleagueDoctorsHeader({super.key, this.selectAll});

  /// In place of the "#": whether all the doctors with pending entries are
  /// selected, null when some of them are, and what selects or unselects them
  /// all. Leave it out when the entries can't be approved.
  final ({bool? value, VoidCallback? onChanged})? selectAll;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(fontWeight: FontWeight.w600);
    final selectAll = this.selectAll;

    return TableCells(
      number: selectAll == null
          ? Text('#', style: style)
          : RxRowCheckbox(
              value: selectAll.value,
              onChanged: selectAll.onChanged,
              semanticLabel: 'Select all doctors with pending entries',
            ),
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

/// How the pending entries of a doctor are approved.
class DoctorApproval {
  const DoctorApproval({
    required this.selected,
    required this.busy,
    required this.onSelected,
    required this.onApproved,
  });

  final bool selected;

  /// While the approval is being saved.
  final bool busy;
  final VoidCallback onSelected;
  final VoidCallback onApproved;
}

/// A doctor with their total, how many entries make it up, and the statuses of
/// those entries.
class ColleagueDoctorRow extends StatelessWidget {
  const ColleagueDoctorRow({
    super.key,
    required this.number,
    required this.doctor,
    required this.onOpen,
    this.greenQuantity = false,
    this.approval,
  });

  final int number;
  final ColleagueDoctor doctor;
  final VoidCallback onOpen;

  /// Whether a quantity above zero is green.
  final bool greenQuantity;

  /// A checkbox in place of the number, and a button in place of the statuses.
  /// Null when there is nothing to approve.
  final DoctorApproval? approval;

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

    final approval = this.approval;

    final row = DecoratedBox(
      decoration: BoxDecoration(
        color: approval?.selected ?? false
            ? colors.primaryContainer.withValues(alpha: 0.35)
            : null,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: TableCells(
        number: approval == null
            ? FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('$number', style: text.bodyMedium),
              )
            : RxRowCheckbox(
                value: approval.selected,
                onChanged: approval.busy ? null : approval.onSelected,
                semanticLabel: 'Select ${doctor.doctorName}',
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
                      : greenQuantity
                      ? bold?.copyWith(
                          color: theme.brightness == Brightness.dark
                              ? AppColors.darkSuccess
                              : AppColors.success,
                        )
                      : bold,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(entries, textAlign: TextAlign.center, style: muted),
                if (approval != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  _ApproveButton(approval),
                ] else
                  for (final status in RxStatus.values)
                    if (doctor.statuses.contains(status)) ...[
                      const SizedBox(height: AppSpacing.xs),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: RxStatusBadge(status),
                      ),
                    ],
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

class _ApproveButton extends StatelessWidget {
  const _ApproveButton(this.approval);

  final DoctorApproval approval;

  @override
  Widget build(BuildContext context) {
    if (approval.busy) {
      return const SizedBox.square(
        dimension: 32,
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.sm),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    return FilledButton(
      onPressed: approval.onApproved,
      style: FilledButton.styleFrom(
        // The theme's is too large for a cell
        minimumSize: const Size(64, 32),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        textStyle: Theme.of(context).textTheme.labelMedium,
      ),
      child: const Text('Approve'),
    );
  }
}

/// Approves the pending entries of every doctor in the report. Shows a spinner
/// while they are loaded or saved.
class ApproveAllButton extends StatefulWidget {
  const ApproveAllButton({
    super.key,
    required this.busy,
    required this.onPressed,
  });

  /// While an approval is being saved.
  final bool busy;

  /// Finds the entries and asks before they are approved.
  final Future<void> Function() onPressed;

  @override
  State<ApproveAllButton> createState() => _ApproveAllButtonState();
}

class _ApproveAllButtonState extends State<ApproveAllButton> {
  bool _isPreparing = false;

  Future<void> _press() async {
    setState(() => _isPreparing = true);
    try {
      await widget.onPressed();
    } finally {
      if (mounted) setState(() => _isPreparing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = widget.busy || _isPreparing;

    return FilledButton.icon(
      onPressed: busy ? null : _press,
      icon: busy
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.done_all_rounded),
      label: const Text('Approve all'),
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
    this.greenQuantity = false,
    required this.approvalOf,
  });

  final ColleagueDoctorsState state;

  /// Shown when there are no doctors.
  final String emptyMessage;
  final VoidCallback onRetry;
  final VoidCallback onNextPage;
  final ValueChanged<ColleagueDoctor> onOpen;

  /// Whether the quantities above zero are green.
  final bool greenQuantity;

  /// Null for a doctor with nothing to approve.
  final DoctorApproval? Function(ColleagueDoctor doctor) approvalOf;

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
            greenQuantity: greenQuantity,
            approval: approvalOf(doctor),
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
