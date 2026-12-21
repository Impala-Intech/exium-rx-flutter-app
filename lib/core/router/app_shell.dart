import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/doctor/presentation/bloc/rx_history_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The floating tabs at the bottom of the main pages. Needs a [RxHistoryBloc] above it.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  // The order of the branches in AppRouter
  static const _homeIndex = 0;
  static const _historyIndex = 1;

  @override
  void initState() {
    super.initState();
    _loadHistoryWhenOpened(null);
  }

  @override
  void didUpdateWidget(AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    _loadHistoryWhenOpened(oldWidget.navigationShell.currentIndex);
  }

  // Every time, because entries are added on another tab
  void _loadHistoryWhenOpened(int? previousIndex) {
    final index = widget.navigationShell.currentIndex;
    if (index == _historyIndex && index != previousIndex) {
      context.read<RxHistoryBloc>().add(const RxHistoryRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.navigationShell;

    return PopScope(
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
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long_rounded),
                label: 'Rx history',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A rounded bar with a shadow, clear of the edges of the screen.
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
          decoration: BoxDecoration(
            color: theme.cardTheme.color,
            borderRadius: _radius,
            border: Border.all(color: colors.outlineVariant),
            boxShadow: [
              BoxShadow(
                color: colors.shadow.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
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
                  );
                }),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
