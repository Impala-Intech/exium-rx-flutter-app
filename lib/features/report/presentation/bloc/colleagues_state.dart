part of 'colleagues_bloc.dart';

enum ColleaguesStatus { loading, loaded, failed }

class ColleaguesState extends Equatable {
  final ColleaguesStatus status;

  /// Why the colleagues couldn't be loaded.
  final String? message;

  /// All of them, by name.
  final List<Colleague> colleagues;
  final String search;

  const ColleaguesState({
    this.status = ColleaguesStatus.loading,
    this.message,
    this.colleagues = const [],
    this.search = '',
  });

  /// The colleagues whose name, user ID, area or region contain the search.
  List<Colleague> get matches {
    if (search.isEmpty) return colleagues;
    final query = search.toLowerCase();
    bool has(String? value) => value?.toLowerCase().contains(query) ?? false;
    return [
      for (final colleague in colleagues)
        if (has(colleague.fullName) ||
            has(colleague.userId) ||
            has(colleague.areaName) ||
            has(colleague.regionName))
          colleague,
    ];
  }

  /// [message] is cleared when it is left out.
  ColleaguesState copyWith({
    ColleaguesStatus? status,
    String? message,
    List<Colleague>? colleagues,
    String? search,
  }) => ColleaguesState(
    status: status ?? this.status,
    message: message,
    colleagues: colleagues ?? this.colleagues,
    search: search ?? this.search,
  );

  @override
  List<Object?> get props => [status, message, colleagues, search];
}
