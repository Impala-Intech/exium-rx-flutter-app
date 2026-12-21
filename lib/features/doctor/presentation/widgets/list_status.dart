import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/core/widgets/exium_flame.dart';
import 'package:material_ui/material_ui.dart';

class ListLoading extends StatelessWidget {
  const ListLoading({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.xl),
    child: Center(
      child: ExiumFlameLoader(
        height: 40,
        color: Theme.of(context).colorScheme.secondary,
      ),
    ),
  );
}

/// Asks for the next page as soon as it is scrolled into view. Give it a key
/// with the page, so it asks again for the page after that.
class NextPageLoader extends StatefulWidget {
  const NextPageLoader({super.key, required this.onVisible});

  final VoidCallback onVisible;

  @override
  State<NextPageLoader> createState() => _NextPageLoaderState();
}

class _NextPageLoaderState extends State<NextPageLoader> {
  @override
  void initState() {
    super.initState();
    widget.onVisible();
  }

  @override
  Widget build(BuildContext context) => const ListLoading();
}

class ListMessage extends StatelessWidget {
  const ListMessage(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.lg),
    child: Text(message, textAlign: TextAlign.center),
  );
}

class ListFailed extends StatelessWidget {
  const ListFailed({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ListMessage(message),
      TextButton(onPressed: onRetry, child: const Text('Try again')),
      const SizedBox(height: AppSpacing.md),
    ],
  );
}
