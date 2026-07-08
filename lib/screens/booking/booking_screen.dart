import 'package:flutter/material.dart';

import '../../data/repositories/booking_repository.dart';
import '../../models/teacher.dart';
import '../../theme/app_colors.dart';
import '../../utils/date_labels.dart';
import '../../widgets/choice_pill.dart';

const _weekdayLabels = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];
const _timeSlots = [
  '09:00 AM',
  '10:00 AM',
  '11:00 AM',
  '03:00 PM',
  '04:00 PM',
  '05:00 PM',
];

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.teacher});

  final Teacher teacher;

  static Future<void> open(BuildContext context, Teacher teacher) {
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => BookingScreen(teacher: teacher)),
    );
  }

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  late DateTime _focusedMonth = DateTime(_today.year, _today.month);
  DateTime? _selectedDate;
  String? _selectedTime;

  static DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  bool _isSubmitting = false;

  bool get _canConfirm =>
      _selectedDate != null && _selectedTime != null && !_isSubmitting;

  void _changeMonth(int delta) {
    final next = DateTime(_focusedMonth.year, _focusedMonth.month + delta);
    final earliest = DateTime(_today.year, _today.month);
    if (next.isBefore(earliest)) return;
    setState(() => _focusedMonth = next);
  }

  Future<void> _confirmBooking() async {
    final teacher = widget.teacher;
    final date = _selectedDate!;
    final time = _selectedTime!;

    setState(() => _isSubmitting = true);
    try {
      await BookingRepository.create(teacher: teacher, date: date, time: time);
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not book this class. $e')),
        );
      }
      return;
    }
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    final dateLabel = formatLongDate(date);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text('Booking Requested'),
        content: Text(
          'Your trial with ${teacher.name} is requested for '
          '$dateLabel at $time. '
          "We'll notify you once ${teacher.name} confirms.",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final teacher = widget.teacher;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Book a Class')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            _TeacherSummaryCard(teacher: teacher),
            const SizedBox(height: 24),
            Text(
              'Choose Date',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            _MonthCalendar(
              focusedMonth: _focusedMonth,
              selectedDate: _selectedDate,
              today: _today,
              onPrevMonth: () => _changeMonth(-1),
              onNextMonth: () => _changeMonth(1),
              onSelectDate: (date) => setState(() => _selectedDate = date),
            ),
            const SizedBox(height: 24),
            Text(
              'Choose Time',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final time in _timeSlots)
                  ChoicePill(
                    label: time,
                    selected: time == _selectedTime,
                    onTap: () => setState(() => _selectedTime = time),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: _canConfirm ? _confirmBooking : null,
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Confirm Booking'),
            ),
            const SizedBox(height: 12),
            Text(
              'You can reschedule up to 24 hours before the class.',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _TeacherSummaryCard extends StatelessWidget {
  const _TeacherSummaryCard({required this.teacher});

  final Teacher teacher;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.secondaryMint.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Text(
              teacher.initials,
              style: textTheme.titleLarge?.copyWith(
                color: AppColors.primaryGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  teacher.name,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${teacher.subject} · ${teacher.locationType.label}',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  teacher.priceLabel,
                  style: textTheme.labelLarge?.copyWith(
                    color: AppColors.primaryGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthCalendar extends StatelessWidget {
  const _MonthCalendar({
    required this.focusedMonth,
    required this.selectedDate,
    required this.today,
    required this.onPrevMonth,
    required this.onNextMonth,
    required this.onSelectDate,
  });

  final DateTime focusedMonth;
  final DateTime? selectedDate;
  final DateTime today;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onSelectDate;

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateTime(
      focusedMonth.year,
      focusedMonth.month + 1,
      0,
    ).day;
    final firstWeekday = DateTime(
      focusedMonth.year,
      focusedMonth.month,
      1,
    ).weekday; // Monday=1 ... Sunday=7
    final leadingBlanks = firstWeekday % 7; // Sunday-first grid
    final isAtEarliestMonth =
        focusedMonth.year == today.year && focusedMonth.month == today.month;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: isAtEarliestMonth ? null : onPrevMonth,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Text(
                '${monthNames[focusedMonth.month - 1]} ${focusedMonth.year}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                onPressed: onNextMonth,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          Row(
            children: [
              for (final label in _weekdayLabels)
                Expanded(
                  child: Center(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var i = 0; i < leadingBlanks; i++) const SizedBox.shrink(),
              for (var day = 1; day <= daysInMonth; day++)
                _DayCell(
                  date: DateTime(focusedMonth.year, focusedMonth.month, day),
                  today: today,
                  selectedDate: selectedDate,
                  onSelectDate: onSelectDate,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.today,
    required this.selectedDate,
    required this.onSelectDate,
  });

  final DateTime date;
  final DateTime today;
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onSelectDate;

  @override
  Widget build(BuildContext context) {
    final isPast = date.isBefore(today);
    final isSelected =
        selectedDate != null &&
        date.year == selectedDate!.year &&
        date.month == selectedDate!.month &&
        date.day == selectedDate!.day;

    return InkWell(
      onTap: isPast ? null : () => onSelectDate(date),
      customBorder: const CircleBorder(),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Container(
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryGreen : Colors.transparent,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            '${date.day}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: isSelected
                  ? Colors.white
                  : isPast
                  ? AppColors.textSecondary.withValues(alpha: 0.5)
                  : AppColors.charcoal,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
