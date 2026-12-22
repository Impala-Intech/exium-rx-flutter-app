import 'package:exium_rx_app/core/config/theme/app_colors.dart';
import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/core/config/theme/theme_bloc.dart';
import 'package:exium_rx_app/core/router/router.dart';
import 'package:exium_rx_app/core/widgets/brand_panel.dart';
import 'package:exium_rx_app/core/widgets/exium_logo.dart';
import 'package:exium_rx_app/core/widgets/glass.dart';
import 'package:exium_rx_app/core/widgets/gradient_scaffold.dart';
import 'package:exium_rx_app/features/auth/domain/entity/user_entity.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:exium_rx_app/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:exium_rx_app/features/update/presentation/bloc/update_bloc.dart';
import 'package:exium_rx_app/features/update/presentation/widgets/update_dialog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The user's details and account settings.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select(
      (AuthBloc bloc) => switch (bloc.state) {
        Authenticated(:final user) => user,
        _ => null,
      },
    );

    return GradientScaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        titleSpacing: AppSpacing.lg,
        title: const ExiumLogo(width: 150),
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Null for a moment while logging out
                  if (user != null) _UserPanel(user: user),
                  const SizedBox(height: AppSpacing.lg),
                  const _AccountCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UserPanel extends StatelessWidget {
  const _UserPanel({required this.user});

  final UserEntity user;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final areaName = user.areaName;

    return BrandPanel(
      flameHeight: 250,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: Container(
        width: double.infinity,
        // Clear of the flame on the right
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          120,
          AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => context.push(AppRoutes.editProfile),
              child: const ProfileAvatar(size: 72),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Hello,', style: text.bodyLarge?.copyWith(color: _dimmed)),
            Text(
              user.fullName ?? user.userId,
              style: text.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              user.designation ?? user.role,
              style: text.bodyLarge?.copyWith(color: AppColors.primary),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (user.fullName != null)
              _Detail(icon: Icons.badge_outlined, label: user.userId),
            if (areaName != null) ...[
              const SizedBox(height: AppSpacing.sm),
              _Detail(icon: Icons.place_outlined, label: areaName),
            ],
            if (user.email case final email?) ...[
              const SizedBox(height: AppSpacing.sm),
              _Detail(icon: Icons.mail_outline_rounded, label: email),
            ],
            if (user.mobile case final mobile?) ...[
              const SizedBox(height: AppSpacing.sm),
              _Detail(icon: Icons.phone_outlined, label: mobile),
            ],
          ],
        ),
      ),
    );
  }

  static const _dimmed = Color(0xFFD5D3F0);
}

class _Detail extends StatelessWidget {
  const _Detail({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: _UserPanel._dimmed),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Glass(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Column(
        children: [
          ListTile(
            contentPadding: _tilePadding,
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Edit profile'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(AppRoutes.editProfile),
          ),
          const Divider(height: 1),
          SwitchListTile(
            contentPadding: _tilePadding,
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark mode'),
            value: theme.brightness == Brightness.dark,
            onChanged: (_) =>
                context.read<ThemeBloc>().add(const ThemeToggled()),
          ),
          const Divider(height: 1),
          ListTile(
            contentPadding: _tilePadding,
            leading: const Icon(Icons.lock_outline_rounded),
            title: const Text('Change password'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(AppRoutes.resetPassword),
          ),
          const Divider(height: 1),
          const _UpdateTile(padding: _tilePadding),
          const Divider(height: 1),
          ListTile(
            contentPadding: _tilePadding,
            iconColor: colors.error,
            textColor: colors.error,
            leading: const Icon(Icons.logout_rounded),
            title: const Text('Log out'),
            onTap: () =>
                context.read<AuthBloc>().add(const AuthLogoutRequested()),
          ),
        ],
      ),
    );
  }

  static const _tilePadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.md,
    vertical: AppSpacing.xs,
  );
}

/// Shows the app's version, and checks for a newer one.
class _UpdateTile extends StatelessWidget {
  const _UpdateTile({required this.padding});

  final EdgeInsetsGeometry padding;

  void _onTap(BuildContext context) {
    final bloc = context.read<UpdateBloc>();
    // Found already, or on its way
    if (bloc.state.release != null) {
      showUpdateDialog(context);
      return;
    }
    bloc.add(const UpdateCheckRequested());
  }

  // Answers the check the user asked for, not the one on launch
  static bool _checkEnded(UpdateState previous, UpdateState current) =>
      previous is UpdateChecking &&
      !previous.quiet &&
      current is! UpdateChecking;

  void _onCheckEnded(BuildContext context, UpdateState state) {
    if (state is UpdateAvailable) {
      showUpdateDialog(context);
      return;
    }
    final message = switch (state) {
      UpdateFailed(:final message) => message,
      UpdateUpToDate() => 'You have the latest version',
      _ => null,
    };
    if (message == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final state = context.watch<UpdateBloc>().state;
    final version = context.read<UpdateBloc>().currentVersion;

    return BlocListener<UpdateBloc, UpdateState>(
      listenWhen: _checkEnded,
      listener: _onCheckEnded,
      child: ListTile(
        contentPadding: padding,
        leading: const Icon(Icons.system_update_outlined),
        title: const Text('Check for updates'),
        subtitle: Text(switch (state) {
          UpdateDownloading(:final progress) =>
            progress == null
                ? 'Downloading the update…'
                : 'Downloading the update… ${(progress * 100).floor()}%',
          UpdateAvailable(:final release) || UpdateDownloaded(:final release) =>
            'Version ${release.version} is available',
          _ => 'Version $version',
        }),
        trailing: switch (state) {
          UpdateChecking() => const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          UpdateAvailable() || UpdateDownloaded() => Badge(
            backgroundColor: colors.primary,
            smallSize: 10,
          ),
          _ => const Icon(Icons.chevron_right_rounded),
        },
        onTap: state is UpdateChecking ? null : () => _onTap(context),
      ),
    );
  }
}
