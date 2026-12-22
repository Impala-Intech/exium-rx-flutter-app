import 'package:equatable/equatable.dart';

/// The total quantity of a month.
class MonthRx extends Equatable {
  /// The 1st of the month.
  final DateTime month;
  final int quantity;

  const MonthRx({required this.month, required this.quantity});

  @override
  List<Object?> get props => [month, quantity];
}
