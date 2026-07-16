import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nail_base/features/appointments/domain/appointment_model.dart';
import 'package:table_calendar/table_calendar.dart';

class CalendarWidget extends StatelessWidget {
  const CalendarWidget({
    super.key,
    required this.selectedDate,
    required this.focusedDate,
    required this.calendarFormat,
    required this.events,
    required this.onDaySelected,
    required this.onPageChanged,
  });

  final DateTime selectedDate;
  final DateTime focusedDate;
  final CalendarFormat calendarFormat;
  final List<Appointment> events;
  final Function(DateTime, DateTime) onDaySelected;
  final Function(DateTime) onPageChanged;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return Card(
      child: TableCalendar<Appointment>(
        locale: 'ru_RU',
        firstDay: now.subtract(const Duration(days: 365)),
        lastDay: now.add(const Duration(days: 365)),
        focusedDay: focusedDate,
        calendarFormat: calendarFormat,
        startingDayOfWeek: StartingDayOfWeek.monday,
        selectedDayPredicate: (day) => isSameDay(selectedDate, day),
        eventLoader: (day) => _getEventsForDay(day, events),
        calendarBuilders: CalendarBuilders(
          headerTitleBuilder: (context, day) {
            return Center(
              child: Text(
                DateFormat('LLLL yyyy', 'ru_RU').format(day),
                style: TextTheme.of(context).titleMedium?.copyWith(
                  fontWeight: .bold,
                  color: ColorScheme.of(context).onSurfaceVariant,
                ),
              ),
            );
          },
        ),
        headerStyle: const HeaderStyle(formatButtonVisible: false),
        calendarStyle: CalendarStyle(
          selectedDecoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            shape: BoxShape.circle,
          ),
          todayDecoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
            shape: BoxShape.circle,
          ),
          markerDecoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondary,
            shape: BoxShape.circle,
          ),
          markersMaxCount: 3,
        ),
        onDaySelected: onDaySelected,
        onPageChanged: onPageChanged,
      ),
    );
  }

  List<Appointment> _getEventsForDay(
    DateTime day,
    List<Appointment> appointments,
  ) {
    return appointments.where((a) {
      return a.dateTime.year == day.year &&
          a.dateTime.month == day.month &&
          a.dateTime.day == day.day;
    }).toList();
  }
}
