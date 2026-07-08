import 'package:flutter/material.dart';

import '../../data/repositories/booking_repository.dart';
import '../../models/booking.dart';
import '../../navigation/main_tab_controller.dart';
import '../../theme/app_colors.dart';
import '../../utils/date_labels.dart';
import '../booking/booking_screen.dart';

const _exploreTabIndex = 1;

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  bool _showUpcoming = true;
  late Future<List<Booking>> _future;

  @override
  void initState() {
    super.initState();
    _future = BookingRepository.fetchForCurrentUser();
  }

  Future<void> _refresh() {
    final future = BookingRepository.fetchForCurrentUser();
    setState(() => _future = future);
    return future;
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Row(
              children: [
                Text(
                  'My Bookings',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _BookingsTabBar(
              showUpcoming: _showUpcoming,
              onChanged: (value) => setState(() => _showUpcoming = value),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Booking>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Could not load your bookings.\n${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final bookings = snapshot.data!;
                final upcoming =
                    bookings.where((b) => !b.date.isBefore(today)).toList()
                      ..sort((a, b) => a.date.compareTo(b.date));
                final past = bookings.where((b) => b.date.isBefore(today)).toList()
                  ..sort((a, b) => b.date.compareTo(a.date));

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: _showUpcoming
                      ? _UpcomingList(bookings: upcoming, today: today)
                      : _PastList(bookings: past),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: ElevatedButton.icon(
              onPressed: () =>
                  MainTabController.of(context).goToTab(_exploreTabIndex),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New Booking'),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingsTabBar extends StatelessWidget {
  const _BookingsTabBar({required this.showUpcoming, required this.onChanged});

  final bool showUpcoming;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _TabLabel(
          label: 'Upcoming',
          selected: showUpcoming,
          onTap: () => onChanged(true),
        ),
        const SizedBox(width: 24),
        _TabLabel(
          label: 'Past',
          selected: !showUpcoming,
          onTap: () => onChanged(false),
        ),
      ],
    );
  }
}

class _TabLabel extends StatelessWidget {
  const _TabLabel({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primaryGreen : AppColors.textSecondary;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: 28,
              height: 3,
              decoration: BoxDecoration(
                color: selected ? AppColors.primaryGreen : Colors.transparent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingList extends StatelessWidget {
  const _UpcomingList({required this.bookings, required this.today});

  final List<Booking> bookings;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return const _EmptyState(message: 'No upcoming bookings yet.');
    }

    final thisWeekEnd = today.add(const Duration(days: 7));
    final nextWeekEnd = today.add(const Duration(days: 14));

    final thisWeek = bookings.where((b) => b.date.isBefore(thisWeekEnd)).toList();
    final nextWeek = bookings
        .where((b) => !b.date.isBefore(thisWeekEnd) && b.date.isBefore(nextWeekEnd))
        .toList();
    final later = bookings.where((b) => !b.date.isBefore(nextWeekEnd)).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      children: [
        if (thisWeek.isNotEmpty) ..._section(context, 'This Week', thisWeek),
        if (nextWeek.isNotEmpty) ..._section(context, 'Next Week', nextWeek),
        if (later.isNotEmpty) ..._section(context, 'Later', later),
      ],
    );
  }

  List<Widget> _section(BuildContext context, String title, List<Booking> items) {
    return [
      Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 10),
      for (final booking in items) ...[
        _BookingCard(booking: booking, canReschedule: true),
        const SizedBox(height: 12),
      ],
      const SizedBox(height: 8),
    ];
  }
}

class _PastList extends StatelessWidget {
  const _PastList({required this.bookings});

  final List<Booking> bookings;

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return const _EmptyState(message: 'No past bookings yet.');
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      children: [
        for (final booking in bookings) ...[
          _BookingCard(booking: booking, canReschedule: false),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    // A scrollable (not just Center) so RefreshIndicator can still detect
    // the pull gesture while the list is empty.
    return LayoutBuilder(
      builder: (context, constraints) {
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: constraints.maxHeight,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.event_busy_rounded,
                        size: 32,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking, required this.canReschedule});

  final Booking booking;
  final bool canReschedule;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final teacher = booking.teacher;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${teacher.subject} with ${teacher.name}',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                '${formatShortDate(booking.date)} · ${booking.time}',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                '${teacher.locationType.label} · ${booking.durationMinutes} mins',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                booking.status.label,
                style: textTheme.labelMedium?.copyWith(
                  color: _statusColor(booking.status),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (canReschedule)
                TextButton(
                  onPressed: () => BookingScreen.open(context, teacher),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryGreen,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 0),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Reschedule'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Color _statusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.confirmed:
        return AppColors.primaryGreen;
      case BookingStatus.pending:
        return AppColors.accentCoral;
      case BookingStatus.completed:
      case BookingStatus.cancelled:
        return AppColors.textSecondary;
    }
  }
}
