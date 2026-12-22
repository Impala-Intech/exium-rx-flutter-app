import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/core/usecases/usecase.dart';
import 'package:exium_rx_app/features/report/domain/entity/colleague.dart';
import 'package:exium_rx_app/features/report/domain/usecases/get_colleagues.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'colleagues_event.dart';
part 'colleagues_state.dart';

/// The mios under the logged-in manager, to choose one from. All of them come
/// at once, so the search is done here.
class ColleaguesBloc extends Bloc<ColleaguesEvent, ColleaguesState> {
  ColleaguesBloc(this._getColleagues) : super(const ColleaguesState()) {
    on<ColleaguesRequested>(_onRequested);
    on<ColleaguesSearched>(
      (event, emit) => emit(state.copyWith(search: event.search.trim())),
    );
  }

  final GetColleagues _getColleagues;

  Future<void> _onRequested(
    ColleaguesRequested event,
    Emitter<ColleaguesState> emit,
  ) async {
    emit(state.copyWith(status: ColleaguesStatus.loading));

    final result = await _getColleagues(NoParams());
    emit(
      result.fold(
        (failure) => state.copyWith(
          status: ColleaguesStatus.failed,
          message: failure.message,
        ),
        (colleagues) => state.copyWith(
          status: ColleaguesStatus.loaded,
          colleagues: colleagues,
        ),
      ),
    );
  }
}
