import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/core/router/router.dart';
import 'package:exium_rx_app/core/widgets/exium_logo.dart';
import 'package:exium_rx_app/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The logo, with the user's avatar on the right to open the profile.
class MainAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MainAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const ExiumLogo(width: 120),
      actions: [
        IconButton(
          tooltip: 'Profile',
          padding: const EdgeInsets.all(AppSpacing.xs),
          icon: const ProfileAvatar(size: 38),
          onPressed: () => context.push(AppRoutes.profile),
        ),
        const SizedBox(width: AppSpacing.sm),
      ],
    );
  }
}
