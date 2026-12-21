/// The days a prescription can be entered for.
enum RxDay {
  today('Today'),
  yesterday('Yesterday');

  const RxDay(this.label);

  final String label;

  /// The calendar date, without a time.
  DateTime get date {
    final now = DateTime.now();
    return DateTime(
      now.year,
      now.month,
      this == yesterday ? now.day - 1 : now.day,
    );
  }
}
