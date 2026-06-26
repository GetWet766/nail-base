import 'package:flutter/material.dart';

class AppointmentStatusSelector extends StatelessWidget {
  final String status;
  final ValueChanged<String> onStatusChanged;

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
              children: [
                Expanded(child: _buildCustomStatusButton(context, 'scheduled', 'Ожидает', Icons.schedule_rounded, Colors.orange)),
                const SizedBox(width: 8),
                Expanded(child: _buildCustomStatusButton(context, 'completed', 'Готово', Icons.check_circle_outline_rounded, Colors.green)),
                const SizedBox(width: 8),
                Expanded(child: _buildCustomStatusButton(context, 'cancelled', 'Отмена', Icons.cancel_outlined, Colors.red)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomStatusButton(BuildContext context, String value, String label, IconData icon, Color color) {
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
            ? color.withOpacity(0.15) 
            : (isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.02)),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : (isDark ? Colors.white10 : Colors.black12),
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon, 
              color: isSelected ? color : Colors.grey,
              size: 24,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? color : Colors.grey,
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
