import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/helpers.dart';
import '../../../services/presentation/providers/services_provider.dart';

class ServiceSelectorCard extends ConsumerWidget {
  final Set<String> selectedServiceIds;
  final int totalDuration;
  final Function(String serviceId, bool isSelected) onServiceToggled;

  const ServiceSelectorCard({
    super.key,
    required this.selectedServiceIds,
    required this.totalDuration,
    required this.onServiceToggled,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final services = ref.watch(servicesProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Выбор услуг *',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                if (totalDuration > 0)
                  Text(
                    'Итого: $totalDuration мин.',
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            services.isEmpty
                ? const Center(child: Text('Услуги отсутствуют.'))
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: services.length,
                    itemBuilder: (context, idx) {
                      final s = services[idx];
                      final isSelected = selectedServiceIds.contains(s.id);
                      return CheckboxListTile(
                        title: Text(s.name),
                        subtitle: Text('${s.durationMinutes} мин. • ${AppHelpers.formatCurrency(s.price)}'),
                        value: isSelected,
                        activeColor: Theme.of(context).colorScheme.primary,
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        onChanged: (val) {
                          if (val != null) {
                            onServiceToggled(s.id, val);
                          }
                        },
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
