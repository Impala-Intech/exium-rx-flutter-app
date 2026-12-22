import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/core/widgets/exium_logo.dart';
import 'package:exium_rx_app/core/widgets/glass.dart';
import 'package:exium_rx_app/core/widgets/gradient_scaffold.dart';
import 'package:exium_rx_app/features/auth/presentation/bloc/reset_password_bloc.dart';
import 'package:exium_rx_app/features/auth/presentation/widgets/password_field.dart';
import 'package:exium_rx_app/core/widgets/submit_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Needs a [ResetPasswordBloc] above it.
class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<ResetPasswordBloc>().add(
      ResetPasswordSubmitted(
        currentPassword: _current.text,
        newPassword: _new.text,
      ),
    );
  }

  // The same rules as resetPasswordSchema in the API
  String? _validateNew(String? value) {
    if (value == null || value.length < 8) {
      return 'New password must be at least 8 characters';
    }
    if (value == _current.text) {
      return 'New password must be different from the current password';
    }
    return null;
  }

  void _onStateChanged(BuildContext context, ResetPasswordState state) {
    final message = switch (state) {
      ResetPasswordSucceeded() => 'Password changed',
      ResetPasswordFailed(:final message) => message,
      _ => null,
    };
    if (message == null) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
    if (state is ResetPasswordSucceeded) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(title: const Text('Change password')),
      body: BlocConsumer<ResetPasswordBloc, ResetPasswordState>(
        listener: _onStateChanged,
        builder: (context, state) => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Glass(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: ExiumLogo(width: 180),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Use at least 8 characters, and a password you are not '
                      'using now.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    PasswordField(
                      controller: _current,
                      label: 'Current password',
                      validator: (value) => value == null || value.isEmpty
                          ? 'Current password is required'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    PasswordField(
                      controller: _new,
                      label: 'New password',
                      autofillHint: AutofillHints.newPassword,
                      validator: _validateNew,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    PasswordField(
                      controller: _confirm,
                      label: 'Confirm new password',
                      autofillHint: AutofillHints.newPassword,
                      textInputAction: TextInputAction.done,
                      onSubmitted: _submit,
                      validator: (value) =>
                          value != _new.text ? "Passwords don't match" : null,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SubmitButton(
                      label: 'Change password',
                      isLoading: state is ResetPasswordInProgress,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
