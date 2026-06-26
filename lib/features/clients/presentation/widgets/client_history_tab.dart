import 'dart:io';
import 'package:flutter/material.dart';
import '../../../appointments/domain/appointment_model.dart';
import '../../../services/domain/service_model.dart';
import '../../../../core/utils/helpers.dart';

class ClientHistoryTab extends StatelessWidget {
  final List<Appointment> appointments;
  final List<Service> services;
  final ValueSetter<Appointment> onEditAppointment;
  final ValueSetter<String> onViewPhoto;

  const ClientHistoryTab({
    super.key,
    required this.appointments,
    required this.services,
    required this.onEditAppointment,
    required this.onViewPhoto,
  });

  @override
  Widget build(BuildContext context) {
    if (appointments.isEmpty) {
      return const Center(child: Text('История визитов пуста.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: appointments.length,
      itemBuilder: (context, index) {
        final app = appointments[index];

        // Match services names
        final appServicesNames = app.serviceIds
            .map((sid) {
              return services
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

        final priceDisplay = AppHelpers.formatCurrency(
          app.totalPrice - app.discount,
        );

        Color statusColor;
        String statusText;
        switch (app.status) {
          case 'completed':
            statusColor = Colors.green;
            statusText = 'Выполнено';
            break;
          case 'cancelled':
            statusColor = Colors.red;
            statusText = 'Отменено';
            break;
          default:
            statusColor = Colors.orange;
            statusText = 'Ожидает';
        }

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppHelpers.formatDate(app.dateTime),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  AppHelpers.formatTime(app.dateTime),
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Text(
                  appServicesNames,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (app.notes.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Заметки: ${app.notes}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                      color: Colors.grey,
                    ),
                  ),
                ],
                if (app.photoPaths.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 80,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: app.photoPaths.length,
                      itemBuilder: (context, idx) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: GestureDetector(
                              onTap: () => onViewPhoto(app.photoPaths[idx]),
                              child: Image.file(
                                File(app.photoPaths[idx]),
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      priceDisplay,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit, size: 20),
                      onPressed: () => onEditAppointment(app),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
