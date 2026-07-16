import 'package:flutter/material.dart';
import 'package:m3e_core/m3e_core.dart';
import 'package:table_calendar/table_calendar.dart';

enum SelectorFormats {
  month(label: 'Месяц', format: CalendarFormat.month),
  twoWeeks(label: '2 недели', format: CalendarFormat.twoWeeks),
  week(label: 'Неделя', format: CalendarFormat.week);

  final String label;
  final CalendarFormat format;

  const SelectorFormats({required this.label, required this.format});
}

class FormatCalendarSelector extends StatelessWidget {
  const FormatCalendarSelector({
    super.key,
    required this.selectedFormat,
    required this.onFormatChanged,
  });

  final SelectorFormats selectedFormat;
  final Function(SelectorFormats) onFormatChanged;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: M3EToggleButtonGroup(
        selectedIndex: selectedFormat.index,
        onSelectedIndexChanged: (value) {
          if (value != null) onFormatChanged(SelectorFormats.values[value]);
        },
        actions: SelectorFormats.values
            .map((e) => M3EToggleButtonGroupAction(label: Text(e.label)))
            .toList(),
      ),
    );
  }
}
