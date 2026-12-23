import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/core/widgets/glass.dart';
import 'package:exium_rx_app/core/widgets/gradient_scaffold.dart';
import 'package:exium_rx_app/core/widgets/main_app_bar.dart';
import 'package:material_ui/material_ui.dart';

/// A page with only a [SliverTableCard], which can be pulled down to refresh.
class TablePage extends StatelessWidget {
  const TablePage({
    super.key,
    required this.onRefresh,
    required this.heading,
    required this.header,
    required this.rows,
    this.bottomBar,
  });

  final RefreshCallback onRefresh;

  /// Under the table, such as actions on its selected rows.
  final Widget? bottomBar;

  /// The same as in the [SliverTableCard].
  final Widget heading;
  final Widget header;
  final Widget rows;

  @override
  Widget build(BuildContext context) => GradientScaffold(
    appBar: const MainAppBar(),
    bottomBar: bottomBar,
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: RefreshIndicator(
          onRefresh: onRefresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverTableCard(heading: heading, header: header, rows: rows),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The card around a heading and its table.
class SliverTableCard extends StatelessWidget {
  const SliverTableCard({
    super.key,
    required this.heading,
    required this.header,
    required this.rows,
  });

  final Widget heading;

  /// The first row of the table.
  final Widget header;

  /// A sliver with the other rows.
  final Widget rows;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.sm,
        // Clear of the floating tabs
        AppSpacing.sm + MediaQuery.paddingOf(context).bottom,
      ),
      sliver: DecoratedSliver(
        // Without a blur, because only the smooth page gradient is behind it
        decoration: glassDecoration(
          context,
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        sliver: SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.md),
          sliver: SliverMainAxisGroup(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: heading,
                ),
              ),
              DecoratedSliver(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: colors.outlineVariant),
                ),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    SliverToBoxAdapter(child: header),
                    rows,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The title of a page inside its card.
class PageHeading extends StatelessWidget {
  const PageHeading({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.xs),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// A row of a table with lines between its cells.
class TableCells extends StatelessWidget {
  const TableCells({
    super.key,
    required this.number,
    required this.main,
    required this.others,
  });

  final Widget number;

  /// Takes the width that the other cells leave.
  final Widget main;
  final List<({double width, Widget child})> others;

  @override
  Widget build(BuildContext context) {
    final line = BoxDecoration(
      border: Border(
        left: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
    );

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: 36, child: Center(child: number)),
          Expanded(
            child: Container(
              decoration: line,
              padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
              alignment: Alignment.centerLeft,
              child: main,
            ),
          ),
          for (final (:width, :child) in others)
            Container(
              width: width,
              decoration: line,
              padding: const EdgeInsets.all(AppSpacing.sm),
              alignment: Alignment.center,
              child: child,
            ),
        ],
      ),
    );
  }
}

/// A message, loader or error in place of the rows of a table, with a line
/// under the header like the rows have.
class SliverTableStatus extends StatelessWidget {
  const SliverTableStatus({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: child,
    ),
  );
}
