import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/doctor_search_field.dart';
import 'package:exium_rx_app/features/doctor/presentation/widgets/list_status.dart';
import 'package:exium_rx_app/features/report/domain/entity/colleague.dart';
import 'package:exium_rx_app/features/report/presentation/bloc/colleagues_bloc.dart';
import 'package:exium_rx_app/features/report/presentation/widgets/colleague_brief.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a bottom sheet to choose a colleague, or all of them when [scope]
/// allows it. Null when it is dismissed.
Future<ColleagueChoice?> showColleaguePicker(
  BuildContext context, {
  required ColleaguesBloc Function() createBloc,
  ColleagueChoice? selected,
  ColleagueScope scope = const ColleagueScope.all(),
}) => _showPickerSheet<ColleagueChoice>(
  context,
  createBloc: createBloc,
  child: _ColleaguePicker(selected: selected, scope: scope),
);

/// Opens a bottom sheet to choose the rm of some colleagues. Null when it is
/// dismissed.
Future<ColleagueRm?> showRmPicker(
  BuildContext context, {
  required ColleaguesBloc Function() createBloc,
  ColleagueRm? selected,
}) => _showPickerSheet<ColleagueRm>(
  context,
  createBloc: createBloc,
  child: _RmPicker(selected: selected),
);

Future<T?> _showPickerSheet<T>(
  BuildContext context, {
  required ColleaguesBloc Function() createBloc,
  required Widget child,
}) => showModalBottomSheet<T>(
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
        child: child,
      ),
    ),
  ),
);

/// The title and search of a picker, above its list.
class _PickerLayout extends StatelessWidget {
  const _PickerLayout({
    required this.title,
    required this.searchHint,
    required this.list,
  });

  final String title;
  final String searchHint;
  final Widget list;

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
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.md),
              DoctorSearchField(
                hintText: searchHint,
                onSearched: (search) => bloc.add(ColleaguesSearched(search)),
              ),
            ],
          ),
        ),
        Expanded(child: list),
      ],
    );
  }
}

/// The loading, failure or empty message of a picker, or null when the
/// colleagues are there.
Widget? _pickerStatus(BuildContext context, ColleaguesState state) {
  final bloc = context.read<ColleaguesBloc>();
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
  return null;
}

EdgeInsets _listPadding(BuildContext context) => EdgeInsets.only(
  bottom: AppSpacing.sm + MediaQuery.viewPaddingOf(context).bottom,
);

class _ColleaguePicker extends StatelessWidget {
  const _ColleaguePicker({required this.selected, required this.scope});

  final ColleagueChoice? selected;
  final ColleagueScope scope;

  @override
  Widget build(BuildContext context) => _PickerLayout(
    title: 'Select colleague',
    searchHint: 'Search by name, user ID, area',
    list: _colleagues(context),
  );

  Widget _colleagues(BuildContext context) {
    final state = context.watch<ColleaguesBloc>().state;
    if (_pickerStatus(context, state) case final status?) return status;

    final rmId = scope.rm?.userId;
    bool inScope(Colleague colleague) =>
        rmId == null || colleague.rm?.userId == rmId;
    final matches = state.matches.where(inScope).toList();
    // All colleagues comes first, unless a search is narrowing the list
    final showAll = scope.allowsAll && state.search.isEmpty;
    if (!state.colleagues.any(inScope)) {
      return const SingleChildScrollView(
        child: ListMessage('This RM has no colleagues yet'),
      );
    }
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
      padding: _listPadding(context),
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

class _RmPicker extends StatelessWidget {
  const _RmPicker({required this.selected});

  final ColleagueRm? selected;

  @override
  Widget build(BuildContext context) => _PickerLayout(
    title: 'Select RM',
    searchHint: 'Search by name, user ID, region',
    list: _rms(context),
  );

  Widget _rms(BuildContext context) {
    final state = context.watch<ColleaguesBloc>().state;
    if (_pickerStatus(context, state) case final status?) return status;

    final rms = state.rms;
    if (rms.isEmpty) {
      return const SingleChildScrollView(
        child: ListMessage('You have no RMs yet'),
      );
    }
    final query = state.search.toLowerCase();
    bool has(String? value) => value?.toLowerCase().contains(query) ?? false;
    final matches = [
      for (final rm in rms)
        if (query.isEmpty ||
            has(rm.fullName) ||
            has(rm.userId) ||
            has(rm.regionName))
          rm,
    ];
    if (matches.isEmpty) {
      return SingleChildScrollView(
        child: ListMessage('No RMs match "${state.search}"'),
      );
    }

    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: _listPadding(context),
      itemCount: matches.length,
      itemBuilder: (context, index) {
        final rm = matches[index];
        final count = state.countOf(rm);
        final isSelected = rm.userId == selected?.userId;
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          selected: isSelected,
          selectedColor: Theme.of(context).colorScheme.onSurface,
          leading: const Icon(Icons.supervisor_account_outlined),
          title: Text(rm.fullName),
          subtitle: Text(
            [
              rm.userId,
              ?rm.regionName,
              count == 1 ? '1 colleague' : '$count colleagues',
            ].where((value) => value.trim().isNotEmpty).join(' · '),
          ),
          trailing: isSelected ? const Icon(Icons.check_rounded) : null,
          onTap: () => Navigator.pop(context, rm),
        );
      },
    );
  }
}
