import 'package:flutter/material.dart';

enum AppointmentStatus {
  scheduled(
    id: 'scheduled',
    label: 'Ожидает',
    historyLabel: 'Ожидает',
    color: Colors.orange,
    icon: Icons.schedule_rounded,
  ),
  completed(
    id: 'completed',
    label: 'Готово',
    historyLabel: 'Выполнено',
    color: Colors.green,
    icon: Icons.check_circle_outline_rounded,
  ),
  cancelled(
    id: 'cancelled',
    label: 'Отмена',
    historyLabel: 'Отменено',
    color: Colors.red,
    icon: Icons.cancel_outlined,
  );

  final String id;
  final String label;
  final String historyLabel;
  final Color color;
  final IconData icon;

  const AppointmentStatus({
    required this.id,
    required this.label,
    required this.historyLabel,
    required this.color,
    required this.icon,
  });

  static AppointmentStatus fromId(String id) {
    if (id == 'pending') {
      return AppointmentStatus.scheduled;
    }
    return AppointmentStatus.values.firstWhere(
      (element) => element.id == id,
      orElse: () => AppointmentStatus.scheduled,
    );
  }
}
