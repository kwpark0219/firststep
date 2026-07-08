import 'teacher.dart';

enum BookingStatus {
  confirmed('Confirmed'),
  pending('Pending'),
  completed('Completed');

  const BookingStatus(this.label);

  final String label;
}

class Booking {
  const Booking({
    required this.teacher,
    required this.date,
    required this.time,
    required this.status,
    this.durationMinutes = 60,
  });

  final Teacher teacher;
  final DateTime date;
  final String time;
  final BookingStatus status;
  final int durationMinutes;
}
