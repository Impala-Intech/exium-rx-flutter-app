import 'package:equatable/equatable.dart';
import 'package:pub_semver/pub_semver.dart';

/// A release of the app on GitHub, with the APK that installs it.
class AppRelease extends Equatable {
  final Version version;

  /// The release's name, or its tag when it has none.
  final String name;

  /// The release notes, as Markdown. Null when there are none.
  final String? notes;

  /// Where the APK downloads from.
  final String apkUrl;

  /// In bytes. Null when GitHub didn't say.
  final int? apkSize;

  /// The release's page on GitHub, for platforms that can't install an APK.
  final String pageUrl;

  final DateTime? publishedAt;

  const AppRelease({
    required this.version,
    required this.name,
    required this.apkUrl,
    required this.pageUrl,
    this.notes,
    this.apkSize,
    this.publishedAt,
  });

  @override
  List<Object?> get props => [version, apkUrl];
}
