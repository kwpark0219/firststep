import 'teacher.dart';

enum BookingStatus {
  confirmed('Confirmed'),
  pending('Pending'),
  completed('Completed'),
  cancelled('Cancelled');

  const BookingStatus(this.label);

  final String label;
}

class Booking {
  const Booking({
    required this.id,
    required this.teacher,
    required this.date,
    required this.time,
    required this.status,
    this.durationMinutes = 60,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as String,
      teacher: Teacher.fromJson(json['teachers'] as Map<String, dynamic>),
      date: DateTime.parse(json['class_date'] as String),
      time: json['class_time'] as String,
      status: BookingStatus.values.byName(json['status'] as String),
      durationMinutes: json['duration_minutes'] as int? ?? 60,
    );
  }

  final String id;
  final Teacher teacher;
  final DateTime date;
  final String time;
  final BookingStatus status;
  final int durationMinutes;
}
