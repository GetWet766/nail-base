import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppointmentDateTimeSelector extends StatelessWidget {
  final DateTime selectedDate;
  final TimeOfDay selectedTime;
  final VoidCallback onSelectDate;
  final VoidCallback onSelectTime;

  const AppointmentDateTimeSelector({
    super.key,
    required this.selectedDate,
    required this.selectedTime,
    required this.onSelectDate,
    required this.onSelectTime,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: onSelectDate,
            borderRadius: BorderRadius.circular(16),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Дата записи',
                prefixIcon: Icon(Icons.calendar_today),
              ),
              child: Text(DateFormat('dd.MM.yyyy').format(selectedDate)),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: InkWell(
            onTap: onSelectTime,
            borderRadius: BorderRadius.circular(16),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Время',
                prefixIcon: Icon(Icons.access_time),
              ),
              child: Text(selectedTime.format(context)),
            ),
          ),
        ),
      ],
    );
  }
}
