import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/core/router/router.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder: replace it with the real home page.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select(
      (AuthBloc bloc) => switch (bloc.state) {
        Authenticated(:final user) => user,
        _ => null,
      },
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Exium Rx')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              user?.fullName ?? user?.userId ?? '',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(user?.designation ?? user?.role ?? ''),
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              onPressed: () => context.push(AppRoutes.resetPassword),
              child: const Text('Change password'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: () =>
                  context.read<AuthBloc>().add(const AuthLogoutRequested()),
              child: const Text('Log out'),
            ),
          ],
        ),
      ),
    );
  }
}
