import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:exium_rx_app/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The logged-in user: their name, designation and area, which is named
/// after their role: an rm's area is their region, a zm's their zone.
class UserInfoCard extends StatelessWidget {
  const UserInfoCard({super.key});

  static String _areaLabel(String role) => switch (role) {
    'rm' => 'Region',
    'zm' => 'Zone',
    _ => 'Area',
  };

  @override
  Widget build(BuildContext context) {
    final user = context.select(
      (AuthBloc bloc) => switch (bloc.state) {
        Authenticated(:final user) => user,
        _ => null,
      },
    );
    if (user == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    String? known(String? value) =>
        value == null || value.trim().isEmpty ? null : value.trim();
    final designation = known(user.designation);
    final area = known(user.areaName);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
      decoration: BoxDecoration(
        color: colors.secondaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          // The name is next to it, and the app bar's opens the profile
          const ExcludeSemantics(child: ProfileAvatar(size: 44)),
          const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  known(user.fullName) ?? user.userId,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (designation != null)
                  Text(
                    designation,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                if (area != null)
                  Row(
                    children: [
                      Icon(
                        Icons.map_outlined,
                        size: 14,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          '${_areaLabel(user.role)}  $area',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: muted,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
