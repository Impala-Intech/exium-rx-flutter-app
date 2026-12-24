import 'dart:convert';

import 'package:file_picker/file_picker.dart';

/// A report to save as a CSV file, which spreadsheet apps open.
class CsvReport {
  const CsvReport({required this.fileName, required this.rows});

  /// With the .csv extension.
  final String fileName;

  /// Each row's cells. A null cell is left empty.
  final List<List<Object?>> rows;

  String get text => rows.map((row) => row.map(_cell).join(',')).join('\r\n');

  // Quoted when it has a comma, a quote or a new line
  static String _cell(Object? value) {
    final text = value?.toString() ?? '';
    if (!text.contains(RegExp('[",\r\n]'))) return text;
    return '"${text.replaceAll('"', '""')}"';
  }

  /// Asks where to save the report. False when the user cancelled.
  Future<bool> save() async {
    // The byte order mark makes Excel read the text as UTF-8
    final bytes = utf8.encode('\uFEFF$text');
    final uri = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: 'text/csv',
      dialogTitle: 'Save report',
    );
    return uri != null;
  }
}

/// Why a report couldn't be made.
class CsvReportException implements Exception {
  const CsvReportException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// "2026-12-24", to put in a file name.
String fileDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// Lower case letters, digits and dashes, to put in a file name.
String fileSlug(String text) => text
    .toLowerCase()
    .replaceAll(RegExp('[^a-z0-9]+'), '-')
    .replaceAll(RegExp(r'^-+|-+$'), '');
