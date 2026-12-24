import 'package:exium_rx_app/core/utils/csv_report.dart';
import 'package:material_ui/material_ui.dart';

/// Makes a report and asks where to save it. Shows a spinner meanwhile and
/// tells how it went.
class DownloadReportButton extends StatefulWidget {
  const DownloadReportButton({super.key, required this.prepare});

  /// Loads what the report needs. Throws a [CsvReportException] to say why it
  /// couldn't.
  final Future<CsvReport> Function() prepare;

  @override
  State<DownloadReportButton> createState() => _DownloadReportButtonState();
}

class _DownloadReportButtonState extends State<DownloadReportButton> {
  bool _isBusy = false;

  Future<void> _download() async {
    setState(() => _isBusy = true);
    final messenger = ScaffoldMessenger.of(context);
    String? message;
    try {
      final report = await widget.prepare();
      if (await report.save()) message = 'Report saved';
    } on CsvReportException catch (error) {
      message = error.message;
    } on Exception catch (error) {
      debugPrint('Report not saved: $error');
      message = "Couldn't save the report";
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
    if (message != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      onPressed: _isBusy ? null : _download,
      icon: _isBusy
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.download_rounded),
      label: Text(_isBusy ? 'Preparing…' : 'Download'),
    );
  }
}
