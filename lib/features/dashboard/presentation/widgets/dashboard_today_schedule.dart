import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:m3e_core/m3e_core.dart';
import '../../../../core/utils/helpers.dart';
import '../../../appointments/domain/appointment_model.dart';
import '../../../clients/domain/client_model.dart';
import '../../../services/domain/service_model.dart';

class DashboardTodaySchedule extends StatelessWidget {
  final List<Appointment> todayApps;
  final List<Client> clientsList;
  final List<Service> servicesList;

  const DashboardTodaySchedule({
    super.key,
    required this.todayApps,
    required this.clientsList,
    required this.servicesList,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return M3ECardColumn(
      emptyBuilder: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Column(
            children: [
              Text(
                '🌸 Сегодня выходной!',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'На сегодня нет запланированных сеансов.',
                style: TextStyle(color: theme.colorScheme.onSurface),
              ),
            ],
          ),
        ),
      ),
      color: theme.colorScheme.surfaceContainer,
      outerRadius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      onTap: (index) {
        final app = todayApps[index];
        final client = clientsList.firstWhere(
          (c) => c.id == app.clientId,
          orElse: () => Client(id: '', name: 'Клиент', phone: '', notes: ''),
        );
        context.push('/client-detail', extra: client);
      },
      children: todayApps.map((app) {
        final client = clientsList.firstWhere(
          (c) => c.id == app.clientId,
          orElse: () => Client(id: '', name: 'Клиент', phone: '', notes: ''),
        );
        final servicesNames = app.serviceIds
            .map((sid) {
              return servicesList
                  .firstWhere(
                    (s) => s.id == sid,
                    orElse: () => Service(
                      id: '',
                      name: 'Услуга',
                      durationMinutes: 0,
                      price: 0,
                    ),
                  )
                  .name;
            })
            .join(', ');

        final statusColor = app.status.color;

        return Row(
          children: [
            Text(
              AppHelpers.formatTime(app.dateTime),
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    client.name,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    servicesNames,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 20,
              height: 28,
              child: Icon(Icons.circle, size: 12, color: statusColor),
            ),
          ],
        );
      }).toList(),
    );
  }
}
