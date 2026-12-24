import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/filter_button.dart';
import 'package:exium_rx_app/features/profile/presentation/widgets/user_info_card.dart';
import 'package:exium_rx_app/features/report/domain/entity/colleague.dart';
import 'package:exium_rx_app/features/report/presentation/bloc/colleagues_bloc.dart';
import 'package:exium_rx_app/features/report/presentation/widgets/colleague_picker.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps the rm a zm chose, whose mios they then choose from. Builds the page
/// with the scope of the colleagues and the intro to put above them: the zm's
/// profile, when [showProfile], and the rm.
class ZmRmScope extends StatefulWidget {
  const ZmRmScope({
    super.key,
    required this.createColleaguesBloc,
    required this.builder,
    this.showProfile = false,
    this.onRmChanged,
  });

  final ColleaguesBloc Function() createColleaguesBloc;
  final bool showProfile;

  /// Called when another rm is chosen, before the page is built again. The
  /// colleague chosen before is not one of theirs.
  final void Function(BuildContext context, ColleagueRm rm)? onRmChanged;

  final Widget Function(
    BuildContext context,
    ColleagueScope scope,
    Widget intro,
  )
  builder;

  @override
  State<ZmRmScope> createState() => _ZmRmScopeState();
}

class _ZmRmScopeState extends State<ZmRmScope> {
  ColleagueRm? _rm;

  Future<void> _pickRm() async {
    final rm = await showRmPicker(
      context,
      createBloc: widget.createColleaguesBloc,
      selected: _rm,
    );
    if (rm == null || !mounted || rm.userId == _rm?.userId) return;
    widget.onRmChanged?.call(context, rm);
    setState(() => _rm = rm);
  }

  @override
  Widget build(BuildContext context) {
    final rm = _rm;
    final theme = Theme.of(context);
    final details = [
      ?rm?.userId,
      ?rm?.designation,
      ?rm?.regionName,
    ].where((value) => value.trim().isNotEmpty).join(' · ');

    final intro = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showProfile) ...[
          const UserInfoCard(),
          const SizedBox(height: AppSpacing.md),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: FilterButton(
            icon: Icons.supervisor_account_outlined,
            placeholder: 'Select RM',
            value: rm?.fullName,
            onPressed: _pickRm,
          ),
        ),
        if (details.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.xs),
            child: Text(
              details,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ],
    );

    return widget.builder(context, ColleagueScope.ofRm(rm), intro);
  }
}
