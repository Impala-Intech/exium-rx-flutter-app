import 'package:exium_rx_app/core/widgets/user_avatar.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:exium_rx_app/features/profile/presentation/bloc/profile_image_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The logged in user's photo, or their initials. Needs the [AuthBloc] and the
/// [ProfileImageCubit] above it.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, this.size = 36, this.name});

  final double size;

  /// Instead of the user's name, for example while it is being edited.
  final String? name;

  @override
  Widget build(BuildContext context) {
    final userName = context.select(
      (AuthBloc bloc) => switch (bloc.state) {
        Authenticated(:final user) => user.fullName ?? user.userId,
        _ => null,
      },
    );
    final image = context.select(
      (ProfileImageCubit cubit) => cubit.state.bytes,
    );

    return UserAvatar(name: name ?? userName, image: image, size: size);
  }
}
