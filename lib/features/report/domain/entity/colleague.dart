import 'package:equatable/equatable.dart';

/// An mio under the logged-in manager.
class Colleague extends Equatable {
  final String userId;
  final String fullName;
  final String? designation;

  /// The mio's own area.
  final String? areaName;

  /// The area of the mio's rm.
  final String? regionName;

  const Colleague({
    required this.userId,
    required this.fullName,
    this.designation,
    this.areaName,
    this.regionName,
  });

  @override
  List<Object?> get props => [
    userId,
    fullName,
    designation,
    areaName,
    regionName,
  ];
}

/// Whose entries a report shows: one colleague's, or all of them.
class ColleagueChoice extends Equatable {
  /// Null for all colleagues.
  final Colleague? colleague;

  const ColleagueChoice.all() : colleague = null;

  const ColleagueChoice.one(Colleague this.colleague);

  /// The filter of the API. Null for all.
  String? get userId => colleague?.userId;

  String get label => colleague?.fullName ?? 'All colleagues';

  @override
  List<Object?> get props => [colleague];
}
