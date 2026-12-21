import 'package:exium_rx_app/core/config/theme/app_colors.dart';
import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/core/widgets/exium_flame.dart';
import 'package:exium_rx_app/core/widgets/exium_logo.dart';
import 'package:exium_rx_app/core/widgets/gradient_scaffold.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Shown while the saved session is checked.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthBloc>().state;
    final theme = Theme.of(context);

    return GradientScaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ExiumLogo(width: 260),
                const SizedBox(height: AppSpacing.xxl),
                if (state is AuthRestoreFailed) ...[
                  Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextButton(
                    onPressed: () =>
                        context.read<AuthBloc>().add(const AuthStarted()),
                    child: const Text('Try again'),
                  ),
                ] else
                  ExiumFlameLoader(
                    color: theme.brightness == Brightness.dark
                        ? AppColors.darkSecondary
                        : AppColors.secondary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
