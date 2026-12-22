part of 'doctor_picker_bloc.dart';

enum DoctorPickerStatus { loading, loaded, failed }

class DoctorPickerState extends Equatable {
  final DoctorPickerStatus status;
  final String search;

  /// Why the doctors couldn't be loaded.
  final String? message;
  final List<DoctorEntity> doctors;
  final int page;
  final bool hasNext;
  final bool nextPageFailed;

  const DoctorPickerState({
    this.status = DoctorPickerStatus.loading,
    this.search = '',
    this.message,
    this.doctors = const [],
    this.page = 1,
    this.hasNext = false,
    this.nextPageFailed = false,
  });

  /// [message] is cleared when it is left out.
  DoctorPickerState copyWith({
    DoctorPickerStatus? status,
    String? message,
    List<DoctorEntity>? doctors,
    int? page,
    bool? hasNext,
    bool? nextPageFailed,
  }) => DoctorPickerState(
    status: status ?? this.status,
    search: search,
    message: message,
    doctors: doctors ?? this.doctors,
    page: page ?? this.page,
    hasNext: hasNext ?? this.hasNext,
    nextPageFailed: nextPageFailed ?? this.nextPageFailed,
  );

  @override
  List<Object?> get props => [
    status,
    search,
    message,
    doctors,
    page,
    hasNext,
    nextPageFailed,
  ];
}
