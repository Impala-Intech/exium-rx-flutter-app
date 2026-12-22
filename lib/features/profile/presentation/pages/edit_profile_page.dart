import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/core/widgets/glass.dart';
import 'package:exium_rx_app/core/widgets/gradient_scaffold.dart';
import 'package:exium_rx_app/core/widgets/submit_button.dart';
import 'package:exium_rx_app/features/auth/domain/entity/user_entity.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/update_profile.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:exium_rx_app/features/profile/presentation/bloc/edit_profile_bloc.dart';
import 'package:exium_rx_app/features/profile/presentation/bloc/profile_image_bloc.dart';
import 'package:exium_rx_app/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

/// Changes the user's photo, name, designation, email and mobile. Needs an
/// [EditProfileBloc], the [ProfileImageBloc] and the [AuthBloc] above it.
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullName;
  late final TextEditingController _designation;
  late final TextEditingController _email;
  late final TextEditingController _mobile;

  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final _mobilePattern = RegExp(r'^\+?[0-9 -]+$');

  @override
  void initState() {
    super.initState();
    final user = switch (context.read<AuthBloc>().state) {
      Authenticated(:final user) => user,
      _ => null,
    };
    _fullName = TextEditingController(text: user?.fullName);
    _designation = TextEditingController(text: user?.designation);
    _email = TextEditingController(text: user?.email);
    _mobile = TextEditingController(text: user?.mobile);
  }

  @override
  void dispose() {
    _fullName.dispose();
    _designation.dispose();
    _email.dispose();
    _mobile.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<EditProfileBloc>().add(
      EditProfileSubmitted(
        ProfileInput(
          fullName: _fullName.text.trim(),
          designation: _designation.text.trim(),
          email: _email.text.trim(),
          mobile: _mobile.text.trim(),
        ),
      ),
    );
  }

  void _onStateChanged(BuildContext context, EditProfileState state) {
    final message = switch (state) {
      EditProfileSucceeded() => 'Profile updated',
      EditProfileFailed(:final message) => message,
      _ => null,
    };
    if (message == null) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    if (state case EditProfileSucceeded(:final user)) {
      context.read<AuthBloc>().add(AuthUserChanged(user));
      Navigator.of(context).maybePop();
    }
  }

  // The limits are the same as updateProfileSchema in the API
  String? Function(String?) _validator(
    String label, {
    required int max,
    bool isRequired = false,
    RegExp? pattern,
  }) => (value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return isRequired ? '$label is required' : null;
    if (text.length > max) return '$label must be at most $max characters';
    if (pattern != null && !pattern.hasMatch(text)) {
      return 'Enter a valid ${label.toLowerCase()}';
    }
    return null;
  };

  @override
  Widget build(BuildContext context) {
    final user = context.select(
      (AuthBloc bloc) => switch (bloc.state) {
        Authenticated(:final user) => user,
        _ => null,
      },
    );

    return GradientScaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: BlocConsumer<EditProfileBloc, EditProfileState>(
        listener: _onStateChanged,
        builder: (context, state) => Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Glass(
                borderRadius: BorderRadius.circular(AppRadius.xl),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (user != null) _Header(user: user, name: _fullName),
                        const SizedBox(height: AppSpacing.lg),
                        TextFormField(
                          controller: _fullName,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.name],
                          decoration: const InputDecoration(
                            labelText: 'Full name *',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                          validator: _validator(
                            'Full name',
                            max: 150,
                            isRequired: true,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _designation,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Designation *',
                            prefixIcon: Icon(Icons.work_outline_rounded),
                          ),
                          validator: _validator(
                            'Designation',
                            max: 50,
                            isRequired: true,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.mail_outline_rounded),
                          ),
                          validator: _validator(
                            'Email address',
                            max: 200,
                            pattern: _emailPattern,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _mobile,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.telephoneNumber],
                          decoration: const InputDecoration(
                            labelText: 'Mobile',
                            hintText: '01XXXXXXXXX',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                          validator: _validator(
                            'Mobile number',
                            max: 14,
                            pattern: _mobilePattern,
                          ),
                          onFieldSubmitted: (_) => _submit(),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        SubmitButton(
                          label: 'Save changes',
                          isLoading: state is EditProfileInProgress,
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The photo, with a button to change it, and the user's ID.
class _Header extends StatelessWidget {
  const _Header({required this.user, required this.name});

  final UserEntity user;
  final TextEditingController name;

  static const _size = 96.0;

  Future<void> _changePhoto(BuildContext context) async {
    final hasPhoto = context.read<ProfileImageBloc>().state.path != null;
    final choice = await showModalBottomSheet<_PhotoChoice>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(context, _PhotoChoice.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(context, _PhotoChoice.gallery),
            ),
            if (hasPhoto)
              ListTile(
                iconColor: Theme.of(context).colorScheme.error,
                textColor: Theme.of(context).colorScheme.error,
                leading: const Icon(Icons.delete_outline_rounded),
                title: const Text('Remove photo'),
                onTap: () => Navigator.pop(context, _PhotoChoice.remove),
              ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;

    final bloc = context.read<ProfileImageBloc>();
    if (choice == _PhotoChoice.remove) {
      bloc.add(const ProfileImageRemoveRequested());
      return;
    }

    final Uint8List? bytes;
    try {
      // Small and compressed, well under the API's 1 MB
      final file = await ImagePicker().pickImage(
        source: choice == _PhotoChoice.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 85,
        preferredCameraDevice: CameraDevice.front,
      );
      bytes = await file?.readAsBytes();
    } on PlatformException {
      if (context.mounted) _show(context, "Couldn't open the photos");
      return;
    }
    if (bytes == null) return;
    bloc.add(ProfileImageUploadRequested(bytes));
  }

  // Tells how a save of the photo went
  static void _onImageChanged(BuildContext context, ProfileImageState state) {
    switch (state.outcome) {
      case ProfileImageSaved(:final user, :final removed):
        context.read<AuthBloc>().add(AuthUserChanged(user));
        _show(context, removed ? 'Photo removed' : 'Photo updated');
      case ProfileImageSaveFailed(:final message):
        _show(context, message);
      case null:
        break;
    }
  }

  static void _show(BuildContext context, String message) =>
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSaving = context.select(
      (ProfileImageBloc bloc) => bloc.state.isSaving,
    );

    return BlocListener<ProfileImageBloc, ProfileImageState>(
      listenWhen: (previous, current) =>
          previous.isSaving && current.outcome != null,
      listener: _onImageChanged,
      child: Column(
        children: [
          SizedBox.square(
            dimension: _size + 8,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // The initials follow the name as it is typed
                ListenableBuilder(
                  listenable: name,
                  builder: (context, _) => ProfileAvatar(
                    size: _size,
                    name: name.text.trim().isEmpty ? user.userId : name.text,
                  ),
                ),
                if (isSaving)
                  Container(
                    width: _size,
                    height: _size,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black38,
                    ),
                    child: const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Material(
                    color: theme.colorScheme.secondary,
                    shape: CircleBorder(
                      side: BorderSide(
                        color: theme.colorScheme.surface,
                        width: 3,
                      ),
                    ),
                    child: IconButton(
                      tooltip: 'Change photo',
                      visualDensity: VisualDensity.compact,
                      iconSize: 18,
                      color: theme.colorScheme.onSecondary,
                      icon: const Icon(Icons.photo_camera_rounded),
                      onPressed: isSaving ? null : () => _changePhoto(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            user.userId,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

enum _PhotoChoice { camera, gallery, remove }
