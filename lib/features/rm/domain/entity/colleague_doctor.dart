import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';

/// An entry that is not reviewed yet.
typedef PendingRx = ({int id, int quantity});

/// A doctor in a colleague report, with the total of the entries that match
/// the filter. 0 for a doctor without any.
class ColleagueDoctor extends Equatable {
  final int doctorId;
  final String doctorName;
  final String? masterId;
  final String? areaName;
  final int quantity;

  /// How many entries make up [quantity].
  final int entries;

  /// Every status that these entries have.
  final Set<RxStatus> statuses;

  /// Those of the entries that can be approved.
  final List<PendingRx> pending;

  const ColleagueDoctor({
    required this.doctorId,
    required this.doctorName,
    this.masterId,
    this.areaName,
    required this.quantity,
    required this.entries,
    this.statuses = const {},
    this.pending = const [],
  });

  /// With the pending entries among [ids] approved.
  ColleagueDoctor withApproved(Set<int> ids) {
    final left = [
      for (final rx in pending)
        if (!ids.contains(rx.id)) rx,
    ];
    if (left.length == pending.length) return this;
    return ColleagueDoctor(
      doctorId: doctorId,
      doctorName: doctorName,
      masterId: masterId,
      areaName: areaName,
      quantity: quantity,
      entries: entries,
      statuses: {
        for (final status in statuses)
          if (status != RxStatus.pending || left.isNotEmpty) status,
        RxStatus.approved,
      },
      pending: left,
    );
  }

  @override
  List<Object?> get props => [
    doctorId,
    doctorName,
    masterId,
    areaName,
    quantity,
    entries,
    statuses,
    pending,
  ];
}

/// The counts of one colleague's entries of today.
class ColleagueToday extends Equatable {
  final int quantity;

  /// How many doctors have a quantity.
  final int doctors;

  const ColleagueToday({required this.quantity, required this.doctors});

  @override
  List<Object?> get props => [quantity, doctors];
}

class ColleagueDoctorsPage extends Equatable {
  final List<ColleagueDoctor> doctors;
  final bool hasNext;

  /// Of all pages.
  final int totalCount;

  /// The entries of each status on all pages, whatever the status of the
  /// filter. Null when an older API left them out.
  final Map<RxStatus, int>? statusCounts;

  const ColleagueDoctorsPage({
    required this.doctors,
    required this.hasNext,
    required this.totalCount,
    this.statusCounts,
  });

  @override
  List<Object?> get props => [doctors, hasNext, totalCount, statusCounts];
}
