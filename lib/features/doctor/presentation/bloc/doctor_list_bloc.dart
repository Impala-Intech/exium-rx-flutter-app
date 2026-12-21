import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/core/error/failures.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_day.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_day_rx.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/get_doctors.dart';
import 'package:exium_rx_app/features/doctor/domain/usecases/set_rx_quantity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'doctor_list_event.dart';
part 'doctor_list_state.dart';

class DoctorListBloc extends Bloc<DoctorListEvent, DoctorListState> {
  DoctorListBloc({
    required this._getDoctors,
    required this._getDayRx,
    required this._setRxQuantity,
  }) : super(const DoctorListState()) {
    on<DoctorListRequested>((event, emit) => _load(emit));
    on<DoctorListSearched>(_onSearched);
    on<DoctorListDayChanged>(_onDayChanged);
    on<DoctorListNextPageRequested>(_onNextPageRequested);
    on<DoctorListQuantityChanged>(_onQuantityChanged);
  }

  static const _pageSize = 20;

  /// How long to wait for the next tap or digit before saving.
  static const saveDelay = Duration(milliseconds: 700);

  final GetDoctors _getDoctors;
  final GetDayRx _getDayRx;
  final SetRxQuantity _setRxQuantity;

  // Events run side by side. A response is dropped when a newer request was
  // made in the meantime.
  int _listRequest = 0;
  int _rxRequest = 0;
  bool _isLoadingNextPage = false;

  // By doctor id
  final _lastChange = <int, int>{};
  final _saving = <int, Future<void>>{};
  // Those whose last save failed, so what the server has is not known
  final _unknown = <int>{};

  Future<void> _load(Emitter<DoctorListState> emit, {String? search}) async {
    await _saveAll(emit);

    final request = ++_listRequest;
    _rxRequest++;
    _isLoadingNextPage = false;
    final date = state.day.date;
    emit(
      state.copyWith(
        status: DoctorListStatus.loading,
        message: () => null,
        search: search,
        doctors: search == null ? null : const [],
        date: date,
        entries: () => null,
      ),
    );

    final (doctors, entries) = await (
      _getDoctors(QueryParams(page: 1, size: _pageSize, search: state.search)),
      _getDayRx(date),
    ).wait;
    if (request != _listRequest) return;

    emit(
      doctors.fold(
        _failed,
        (page) => entries.fold(
          _failed,
          (entries) => _withEntries(entries).copyWith(
            status: DoctorListStatus.loaded,
            doctors: page.doctors,
            page: 1,
            hasNext: page.hasNext,
            nextPageFailed: false,
          ),
        ),
      ),
    );
  }

  DoctorListState _failed(Failure failure) => state.copyWith(
    status: DoctorListStatus.failed,
    message: () => failure.message,
  );

  DoctorListState _withEntries(List<RxEntity> entries) {
    _unknown.clear();
    final byDoctor = <int, List<RxEntity>>{};
    for (final rx in entries) {
      (byDoctor[rx.doctorId] ??= []).add(rx);
    }
    return state.copyWith(entries: () => byDoctor);
  }

  Future<void> _onSearched(
    DoctorListSearched event,
    Emitter<DoctorListState> emit,
  ) async {
    final search = event.search.trim();
    if (search == state.search) return;
    await _load(emit, search: search);
  }

  Future<void> _onDayChanged(
    DoctorListDayChanged event,
    Emitter<DoctorListState> emit,
  ) async {
    // Before the change, because they belong to the other day
    await _saveAll(emit);
    if (event.day == state.day) return;

    emit(state.copyWith(day: event.day));
    await _loadEntries(emit);
  }

  /// Leaves the doctors as they are, unless those are not loaded either.
  Future<void> _loadEntries(Emitter<DoctorListState> emit) async {
    if (state.status != DoctorListStatus.loaded) return _load(emit);

    final request = ++_rxRequest;
    final date = state.day.date;
    emit(state.copyWith(date: date, entries: () => null));

    final result = await _getDayRx(date);
    if (request != _rxRequest) return;
    emit(result.fold(_failed, _withEntries));
  }

  Future<void> _onNextPageRequested(
    DoctorListNextPageRequested event,
    Emitter<DoctorListState> emit,
  ) async {
    if (state.status != DoctorListStatus.loaded ||
        !state.hasNext ||
        _isLoadingNextPage) {
      return;
    }
    final request = _listRequest;
    final page = state.page + 1;
    _isLoadingNextPage = true;
    emit(state.copyWith(nextPageFailed: false));

    final result = await _getDoctors(
      QueryParams(page: page, size: _pageSize, search: state.search),
    );
    if (request != _listRequest) return;
    _isLoadingNextPage = false;
    emit(
      result.fold(
        (_) => state.copyWith(nextPageFailed: true),
        (next) => state.copyWith(
          doctors: [...state.doctors, ...next.doctors],
          page: page,
          hasNext: next.hasNext,
        ),
      ),
    );
  }

  Future<void> _onQuantityChanged(
    DoctorListQuantityChanged event,
    Emitter<DoctorListState> emit,
  ) async {
    final id = event.doctorId;
    if (state.entries == null) return;

    // The app was left open past midnight
    if (state.day.date != state.date) {
      emit(
        state.copyWith(
          saveError: RxSaveError(
            'The date has changed. Check it and enter the quantity again',
          ),
        ),
      );
      return _loadEntries(emit);
    }

    final change = _lastChange[id] = (_lastChange[id] ?? 0) + 1;
    emit(_withDraft(id, event.quantity));

    await Future<void>.delayed(saveDelay);
    // A newer change saves both
    if (change == _lastChange[id]) await _save(id, emit);
  }

  DoctorListState _withDraft(int doctorId, int? quantity) {
    final drafts = {...state.drafts}..remove(doctorId);
    if (quantity != null) drafts[doctorId] = quantity;
    return state.copyWith(drafts: drafts);
  }

  Future<void> _saveAll(Emitter<DoctorListState> emit) async {
    while (state.drafts.isNotEmpty) {
      await Future.wait([for (final id in state.drafts.keys) _save(id, emit)]);
    }
  }

  // One at a time for each doctor
  Future<void> _save(int doctorId, Emitter<DoctorListState> emit) async {
    while (_saving[doctorId] != null) {
      await _saving[doctorId];
    }
    final quantity = state.drafts[doctorId];
    if (quantity == null) return;

    final saving = _saving[doctorId] = _saveDraft(doctorId, quantity, emit);
    try {
      await saving;
    } finally {
      _saving.remove(doctorId);
    }
  }

  Future<void> _saveDraft(
    int doctorId,
    int draft,
    Emitter<DoctorListState> emit,
  ) async {
    if (_unknown.contains(doctorId)) {
      final failure = await _reloadDoctor(doctorId, emit);
      if (failure != null) return emit(_rejected(doctorId, failure.message));
    }

    final entries = state.entries?[doctorId] ?? const <RxEntity>[];
    final reviewed = entries.reviewedQuantity;
    if (draft < reviewed) {
      return emit(
        _rejected(
          doctorId,
          "$reviewed already reviewed, so the quantity can't be lower",
        ),
      );
    }

    final result = await _setRxQuantity(
      SetRxQuantityParams(
        doctorId: doctorId,
        date: state.date!,
        entries: entries,
        quantity: draft,
      ),
    );
    await result.fold(
      (failure) async {
        _unknown.add(doctorId);
        await _reloadDoctor(doctorId, emit);
        emit(_rejected(doctorId, failure.message));
      },
      (saved) async => emit(
        // Keeps a change that was made while this one was saved
        (state.drafts[doctorId] == draft ? _withDraft(doctorId, null) : state)
            .copyWith(entries: () => {...?state.entries, doctorId: saved}),
      ),
    );
  }

  /// Shows the quantity the server has again.
  DoctorListState _rejected(int doctorId, String message) =>
      _withDraft(doctorId, null).copyWith(saveError: RxSaveError(message));

  Future<Failure?> _reloadDoctor(
    int doctorId,
    Emitter<DoctorListState> emit,
  ) async {
    final result = await _getDayRx(state.date!);
    return result.fold((failure) => failure, (entries) {
      _unknown.remove(doctorId);
      // Only this doctor, because others may be saving
      final ofDoctor = entries.where((rx) => rx.doctorId == doctorId).toList();
      emit(
        state.copyWith(entries: () => {...?state.entries, doctorId: ofDoctor}),
      );
      return null;
    });
  }
}
