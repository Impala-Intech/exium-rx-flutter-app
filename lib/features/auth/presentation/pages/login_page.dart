import 'dart:math' as math;

import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/core/widgets/brand_panel.dart';
import 'package:exium_rx_app/core/widgets/exium_logo.dart';
import 'package:exium_rx_app/core/widgets/glass.dart';
import 'package:exium_rx_app/core/widgets/gradient_scaffold.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:exium_rx_app/features/auth/presentation/widgets/login_form.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  static const _sheetRadius = Radius.circular(32);
  static const _behindSheet = 96.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final safeArea = MediaQuery.paddingOf(context);
    // Of the whole screen, so the panel doesn't shrink with the keyboard open
    final panelHeight =
        safeArea.top +
        (MediaQuery.sizeOf(context).height * 0.28).clamp(140.0, 260.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: GradientScaffold(
        body: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: Stack(
              children: [
                SizedBox(
                  // Runs on behind the glass of the sheet
                  height: panelHeight + _behindSheet,
                  width: double.infinity,
                  child: BrandPanel(
                    flameHeight: panelHeight * 1.35,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        safeArea.top,
                        AppSpacing.xxl * 2,
                        _behindSheet + AppSpacing.lg,
                      ),
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        child: Text(
                          'Exium Rx\nGeneration',
                          style: theme.textTheme.headlineLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: panelHeight),
                  child: Glass(
                    borderRadius: const BorderRadius.vertical(
                      top: _sheetRadius,
                    ),
                    child: Container(
                      constraints: BoxConstraints(
                        minHeight: math.max(
                          0,
                          constraints.maxHeight - panelHeight,
                        ),
                      ),
                      width: double.infinity,
                      alignment: Alignment.topCenter,
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.xl,
                        AppSpacing.lg,
                        AppSpacing.lg + safeArea.bottom,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Center(child: ExiumLogo(width: 230)),
                            const SizedBox(height: AppSpacing.xl),
                            Text(
                              'Log in to continue',
                              style: theme.textTheme.titleLarge,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            const _LoginMessage(),
                            const LoginForm(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// A wrong password, or why the user was logged out
class _LoginMessage extends StatelessWidget {
  const _LoginMessage();

  @override
  Widget build(BuildContext context) {
    final message = context.select(
      (AuthBloc bloc) => switch (bloc.state) {
        Unauthenticated(:final message) => message,
        _ => null,
      },
    );
    if (message == null) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Semantics(
        liveRegion: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.errorContainer,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  size: 20,
                  color: colors.onErrorContainer,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    message,
                    style: TextStyle(color: colors.onErrorContainer),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
