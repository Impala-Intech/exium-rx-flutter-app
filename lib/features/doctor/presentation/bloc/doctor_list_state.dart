part of 'doctor_list_bloc.dart';

enum DoctorListStatus { loading, loaded, failed }

/// Why a quantity wasn't saved. Not equal to one with the same message, so
/// every failure is shown.
class RxSaveError {
  RxSaveError(this.message);

  final String message;
}

class DoctorListState extends Equatable {
  final DoctorListStatus status;

  /// Why the list couldn't be loaded.
  final String? message;
  final String search;
  final RxDay day;

  /// The date of [day] when [entries] were requested.
  final DateTime? date;

  /// Kept while the list is refreshed.
  final List<DoctorEntity> doctors;
  final int page;
  final bool hasNext;
  final bool nextPageFailed;

  /// The saved prescriptions of [date] by doctor id. Null while they load.
  final Map<int, List<RxEntity>>? entries;

  /// The quantities that are not saved yet, by doctor id.
  final Map<int, int> drafts;
  final RxSaveError? saveError;

  const DoctorListState({
    this.status = DoctorListStatus.loading,
    this.message,
    this.search = '',
    this.day = RxDay.today,
    this.date,
    this.doctors = const [],
    this.page = 1,
    this.hasNext = false,
    this.nextPageFailed = false,
    this.entries,
    this.drafts = const {},
    this.saveError,
  });

  /// With the changes that are not saved yet. Null while it loads.
  int? quantityOf(int doctorId) => entries == null
      ? null
      : drafts[doctorId] ?? entries![doctorId]?.totalQuantity ?? 0;

  /// The quantity of all doctors together, also those not in the list. Null
  /// while it loads.
  int? get totalQuantity => _quantities?.fold<int>(0, (sum, q) => sum + q);

  /// How many doctors have a quantity. Null while it loads.
  int? get doctorsWithRx => _quantities?.where((q) => q > 0).length;

  Iterable<int>? get _quantities => entries == null
      ? null
      : {...entries!.keys, ...drafts.keys}.map((id) => quantityOf(id)!);

  /// [message] and [entries] are functions, so they can be set to null.
  DoctorListState copyWith({
    DoctorListStatus? status,
    String? Function()? message,
    String? search,
    RxDay? day,
    DateTime? date,
    List<DoctorEntity>? doctors,
    int? page,
    bool? hasNext,
    bool? nextPageFailed,
    Map<int, List<RxEntity>>? Function()? entries,
    Map<int, int>? drafts,
    RxSaveError? saveError,
  }) => DoctorListState(
    status: status ?? this.status,
    message: message == null ? this.message : message(),
    search: search ?? this.search,
    day: day ?? this.day,
    date: date ?? this.date,
    doctors: doctors ?? this.doctors,
    page: page ?? this.page,
    hasNext: hasNext ?? this.hasNext,
    nextPageFailed: nextPageFailed ?? this.nextPageFailed,
    entries: entries == null ? this.entries : entries(),
    drafts: drafts ?? this.drafts,
    saveError: saveError ?? this.saveError,
  );

  @override
  List<Object?> get props => [
    status,
    message,
    search,
    day,
    date,
    doctors,
    page,
    hasNext,
    nextPageFailed,
    entries,
    drafts,
    saveError,
  ];
}
