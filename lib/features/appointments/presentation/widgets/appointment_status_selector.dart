import 'package:flutter/material.dart';
import '../../domain/appointment_status.dart';

class AppointmentStatusSelector extends StatelessWidget {
  final AppointmentStatus status;
  final ValueChanged<AppointmentStatus> onStatusChanged;

  const AppointmentStatusSelector({
    super.key,
    required this.status,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Статус записи',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 16),
            Row(
              children: AppointmentStatus.values.asMap().entries.map((entry) {
                final index = entry.key;
                final s = entry.value;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: index < AppointmentStatus.values.length - 1 ? 8.0 : 0.0,
                    ),
                    child: _buildCustomStatusButton(context, s),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomStatusButton(BuildContext context, AppointmentStatus value) {
    final isSelected = status == value;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return InkWell(
      onTap: () => onStatusChanged(value),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected 
            ? value.color.withOpacity(0.15) 
            : (isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.02)),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? value.color : (isDark ? Colors.white10 : Colors.black12),
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(
              value.icon, 
              color: isSelected ? value.color : Colors.grey,
              size: 24,
            ),
            const SizedBox(height: 6),
            Text(
              value.label,
              style: TextStyle(
                color: isSelected ? value.color : Colors.grey,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

