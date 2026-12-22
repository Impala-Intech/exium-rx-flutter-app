import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/doctor_search_field.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/list_status.dart';
import 'package:exium_rx_app/features/report/domain/entity/colleague.dart';
import 'package:exium_rx_app/features/report/presentation/bloc/colleagues_bloc.dart';
import 'package:exium_rx_app/features/report/presentation/widgets/colleague_brief.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a bottom sheet to choose a colleague, or all of them. Null when it is
/// dismissed.
Future<ColleagueChoice?> showColleaguePicker(
  BuildContext context, {
  required ColleaguesBloc Function() createBloc,
  ColleagueChoice? selected,
}) => showModalBottomSheet<ColleagueChoice>(
  context: context,
  isScrollControlled: true,
  // Above the tabs
  useRootNavigator: true,
  useSafeArea: true,
  showDragHandle: true,
  constraints: const BoxConstraints(maxWidth: 560),
  builder: (context) => Padding(
    // Above the keyboard
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: FractionallySizedBox(
      heightFactor: 0.9,
      child: BlocProvider(
        create: (_) => createBloc()..add(const ColleaguesRequested()),
        child: _ColleaguePicker(selected: selected),
      ),
    ),
  ),
);

class _ColleaguePicker extends StatelessWidget {
  const _ColleaguePicker({required this.selected});

  final ColleagueChoice? selected;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ColleaguesBloc>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Select colleague',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              DoctorSearchField(
                hintText: 'Search by name, user ID, area',
                onSearched: (search) => bloc.add(ColleaguesSearched(search)),
              ),
            ],
          ),
        ),
        Expanded(child: _colleagues(context)),
      ],
    );
  }

  Widget _colleagues(BuildContext context) {
    final bloc = context.read<ColleaguesBloc>();
    final state = context.watch<ColleaguesBloc>().state;
    if (state.status == ColleaguesStatus.loading) {
      return const Align(alignment: Alignment.topCenter, child: ListLoading());
    }
    if (state.status == ColleaguesStatus.failed) {
      return SingleChildScrollView(
        child: ListFailed(
          message: state.message ?? '',
          onRetry: () => bloc.add(const ColleaguesRequested()),
        ),
      );
    }
    if (state.colleagues.isEmpty) {
      return const SingleChildScrollView(
        child: ListMessage('You have no colleagues yet'),
      );
    }

    final matches = state.matches;
    // All colleagues comes first, unless a search is narrowing the list
    final showAll = state.search.isEmpty;
    if (matches.isEmpty) {
      return SingleChildScrollView(
        child: ListMessage('No colleagues match "${state.search}"'),
      );
    }

    Widget tile(ColleagueChoice choice, {String? subtitle}) {
      final isSelected = choice == selected;
      return ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        selected: isSelected,
        selectedColor: Theme.of(context).colorScheme.onSurface,
        leading: Icon(
          choice.colleague == null
              ? Icons.groups_outlined
              : Icons.person_outline_rounded,
        ),
        title: Text(choice.label),
        subtitle: subtitle == null ? null : Text(subtitle),
        trailing: isSelected ? const Icon(Icons.check_rounded) : null,
        onTap: () => Navigator.pop(context, choice),
      );
    }

    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(
        bottom: AppSpacing.sm + MediaQuery.viewPaddingOf(context).bottom,
      ),
      itemCount: matches.length + (showAll ? 1 : 0),
      itemBuilder: (context, index) {
        if (showAll && index == 0) {
          return tile(
            const ColleagueChoice.all(),
            subtitle: state.colleagues.length == 1
                ? '1 colleague'
                : '${state.colleagues.length} colleagues',
          );
        }
        final colleague = matches[index - (showAll ? 1 : 0)];
        return tile(
          ColleagueChoice.one(colleague),
          subtitle: colleagueDetails(colleague),
        );
      },
    );
  }
}
