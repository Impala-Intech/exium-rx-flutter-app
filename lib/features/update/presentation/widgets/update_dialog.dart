import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/update/domain/entity/app_release.dart';
import 'package:exium_rx_app/features/update/presentation/bloc/update_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Offers the release the [UpdateBloc] found, and shows its download.
/// Needs the [UpdateBloc] above it.
Future<void> showUpdateDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => BlocProvider.value(
      value: context.read<UpdateBloc>(),
      child: const UpdateDialog(),
    ),
  );
}

class UpdateDialog extends StatelessWidget {
  const UpdateDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<UpdateBloc>();

    return BlocBuilder<UpdateBloc, UpdateState>(
      builder: (context, state) {
        final release = state.release;
        // The check started again from somewhere else
        if (release == null) {
          return const AlertDialog(
            content: SizedBox(
              height: 80,
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        return AlertDialog(
          icon: const Icon(Icons.system_update_rounded),
          title: const Text('Update available'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Versions(release: release, current: bloc.currentVersion),
                if (release.notes case final notes?) ...[
                  const SizedBox(height: AppSpacing.md),
                  _Notes(notes: notes),
                ],
                const SizedBox(height: AppSpacing.md),
                _Status(state: state),
              ],
            ),
          ),
          actions: _actions(context, bloc, state, release),
        );
      },
    );
  }

  List<Widget> _actions(
    BuildContext context,
    UpdateBloc bloc,
    UpdateState state,
    AppRelease release,
  ) {
    void close() => Navigator.of(context).pop();

    if (!bloc.canInstall) {
      return [
        TextButton(onPressed: close, child: const Text('Later')),
        FilledButton(
          onPressed: () {
            close();
            launchUrl(
              Uri.parse(release.pageUrl),
              mode: LaunchMode.externalApplication,
            );
          },
          child: const Text('Open on GitHub'),
        ),
      ];
    }

    return switch (state) {
      UpdateDownloading() => [
        TextButton(
          onPressed: () => bloc.add(const UpdateDownloadCancelled()),
          child: const Text('Cancel'),
        ),
        // The download goes on without the dialog
        FilledButton.tonal(onPressed: close, child: const Text('Hide')),
      ],
      UpdateDownloaded() => [
        TextButton(onPressed: close, child: const Text('Later')),
        FilledButton(
          onPressed: () => bloc.add(const UpdateInstallRequested()),
          child: const Text('Install'),
        ),
      ],
      UpdateFailed() => [
        TextButton(onPressed: close, child: const Text('Later')),
        FilledButton(
          onPressed: () => bloc.add(const UpdateDownloadRequested()),
          child: const Text('Try again'),
        ),
      ],
      _ => [
        TextButton(onPressed: close, child: const Text('Later')),
        FilledButton(
          onPressed: () => bloc.add(const UpdateDownloadRequested()),
          child: const Text('Update'),
        ),
      ],
    };
  }
}

class _Versions extends StatelessWidget {
  const _Versions({required this.release, required this.current});

  final AppRelease release;
  final String current;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final size = release.apkSize;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Version ${release.version}',
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          ['You have $current', if (size != null) _megabytes(size)].join(' · '),
          style: text.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// The release notes, as they were written, scrolling when long.
class _Notes extends StatelessWidget {
  const _Notes({required this.notes});

  final String notes;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      constraints: const BoxConstraints(maxHeight: 200),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Text(notes, style: Theme.of(context).textTheme.bodyMedium),
      ),
    );
  }
}

class _Status extends StatelessWidget {
  const _Status({required this.state});

  final UpdateState state;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return switch (state) {
      UpdateDownloading(:final progress, :final release) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: LinearProgressIndicator(value: progress, minHeight: 6),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(switch ((progress, release.apkSize)) {
            (final p?, final size?) =>
              'Downloading… ${_megabytes((p * size).round(), unit: false)}'
                  ' of ${_megabytes(size)}',
            (final p?, null) => 'Downloading… ${(p * 100).floor()}%',
            _ => 'Downloading…',
          }, style: text.bodySmall),
        ],
      ),
      UpdateDownloaded(:final error) => Text(
        error ??
            'Downloaded. If the installer closed before the update was '
                'installed, press Install.',
        style: text.bodySmall?.copyWith(
          color: error != null ? colors.error : null,
        ),
      ),
      UpdateFailed(:final message) => Text(
        message,
        style: text.bodySmall?.copyWith(color: colors.error),
      ),
      _ => const SizedBox.shrink(),
    };
  }
}

String _megabytes(int bytes, {bool unit = true}) {
  final value = (bytes / (1024 * 1024)).toStringAsFixed(1);
  return unit ? '$value MB' : value;
}
