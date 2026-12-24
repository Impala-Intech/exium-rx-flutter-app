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

  /// The mio's rm. Null when the API did not send it.
  final ColleagueRm? rm;

  const Colleague({
    required this.userId,
    required this.fullName,
    this.designation,
    this.areaName,
    this.regionName,
    this.rm,
  });

  @override
  List<Object?> get props => [
    userId,
    fullName,
    designation,
    areaName,
    regionName,
    rm,
  ];
}

/// The rm of some colleagues, for a manager above the rms to choose from.
class ColleagueRm extends Equatable {
  final String userId;
  final String fullName;
  final String? designation;

  /// The rm's own area.
  final String? regionName;

  const ColleagueRm({
    required this.userId,
    required this.fullName,
    this.designation,
    this.regionName,
  });

  @override
  List<Object?> get props => [userId, fullName, designation, regionName];
}

/// Which colleagues a manager may choose. An rm chooses from all of theirs,
/// or all of them at once. A zm first chooses an rm, then one of their mios.
class ColleagueScope extends Equatable {
  /// Every colleague, and all of them at once.
  const ColleagueScope.all() : rm = null, byRm = false;

  /// One mio of [rm]. Null while no rm is chosen.
  const ColleagueScope.ofRm(this.rm) : byRm = true;

  final ColleagueRm? rm;

  /// Whether an rm has to be chosen first.
  final bool byRm;

  /// Whether a colleague can be chosen yet.
  bool get canPick => !byRm || rm != null;

  /// Whether all colleagues at once may be chosen.
  bool get allowsAll => !byRm;

  @override
  List<Object?> get props => [rm, byRm];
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
