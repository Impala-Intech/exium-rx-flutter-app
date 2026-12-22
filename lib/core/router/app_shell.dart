import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/core/widgets/glass.dart';
import 'package:exium_rx_app/features/update/presentation/bloc/update_bloc.dart';
import 'package:exium_rx_app/features/update/presentation/widgets/update_dialog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The floating tabs at the bottom of the main pages of a role. The first tab
/// is the home.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.navigationShell,
    required this.destinations,
    this.onTabOpened,
  });

  final StatefulNavigationShell navigationShell;

  /// One for each branch, in the same order.
  final List<NavigationDestination> destinations;

  /// Called with the index of a tab each time it is opened, and with the
  /// first one shown.
  final void Function(BuildContext context, int index)? onTabOpened;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const _homeIndex = 0;

  @override
  void initState() {
    super.initState();
    _notifyOpened(null);
    // Once a run of the app, after logging in
    context.read<UpdateBloc>().add(const UpdateLaunchCheckRequested());
  }

  @override
  void didUpdateWidget(AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    _notifyOpened(oldWidget.navigationShell.currentIndex);
  }

  void _notifyOpened(int? previousIndex) {
    final index = widget.navigationShell.currentIndex;
    if (index != previousIndex) widget.onTabOpened?.call(context, index);
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.navigationShell;

    return BlocListener<UpdateBloc, UpdateState>(
      // Offers what the check on launch found. The user's own checks are
      // answered where they asked.
      listenWhen: (previous, current) =>
          previous is UpdateChecking &&
          previous.quiet &&
          current is UpdateAvailable,
      listener: (context, _) => showUpdateDialog(context),
      child: PopScope(
        // Back goes to the home tab before it leaves the app
        canPop: shell.currentIndex == _homeIndex,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) shell.goBranch(_homeIndex);
        },
        child: Scaffold(
          body: shell,
          // The pages scroll on behind the tabs
          extendBody: true,
          bottomNavigationBar: _FloatingBar(
            child: NavigationBar(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: shell.goBranch,
              destinations: widget.destinations,
            ),
          ),
        ),
      ),
    );
  }
}

/// A rounded bar of glass, clear of the edges of the screen.
class _FloatingBar extends StatelessWidget {
  const _FloatingBar({required this.child});

  final NavigationBar child;

  static final _radius = BorderRadius.circular(28);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.sm + AppSpacing.xs,
      ),
      // As high as the bar, not the whole screen
      child: Center(
        heightFactor: 1,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Glass(
            borderRadius: _radius,
            child: NavigationBarTheme(
              data: NavigationBarThemeData(
                height: 68,
                elevation: 0,
                backgroundColor: Colors.transparent,
                indicatorColor: colors.primary,
                iconTheme: WidgetStateProperty.resolveWith(
                  (states) => IconThemeData(
                    size: 24,
                    color: states.contains(WidgetState.selected)
                        ? colors.onPrimary
                        : colors.onSurfaceVariant,
                  ),
                ),
                labelTextStyle: WidgetStateProperty.resolveWith((states) {
                  final isSelected = states.contains(WidgetState.selected);
                  return theme.textTheme.bodySmall?.copyWith(
                    color: isSelected
                        ? colors.onSurface
                        : colors.onSurfaceVariant,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    // So "Doctor history" fits on one line on a small phone
                    fontSize: 11,
                    letterSpacing: 0,
                  );
                }),
              ),
              // Larger labels would not fit next to each other
              child: MediaQuery.withNoTextScaling(child: child),
            ),
          ),
        ),
      ),
    );
  }
}
