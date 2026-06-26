import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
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
    if (todayApps.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Column(
            children: [
              Text(
                '🌸 Сегодня выходной!',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'На сегодня нет запланированных сеансов.',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: todayApps.length,
      itemBuilder: (context, index) {
        final app = todayApps[index];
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

        Color statusColor;
        switch (app.status) {
          case 'completed':
            statusColor = Colors.green;
            break;
          case 'cancelled':
            statusColor = Colors.red;
            break;
          default:
            statusColor = Colors.orange;
        }

        return Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Card(
            child: ListTile(
              leading: Text(
                AppHelpers.formatTime(app.dateTime),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              title: Text(
                client.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                servicesNames,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Icon(Icons.circle, size: 12, color: statusColor),
              onTap: () {
                context.push('/client-detail', extra: client);
              },
            ),
          ),
        );
      },
    );
  }
}
