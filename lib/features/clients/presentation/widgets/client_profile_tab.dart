import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:nail_base/shared/widgets/xr_navigation_bar.dart';
import '../../domain/client_model.dart';
import '../../../appointments/domain/appointment_model.dart';
import '../../../../core/utils/helpers.dart';

class ClientProfileTab extends ConsumerWidget {
  final Client client;
  final Appointment? nextApp;
  final ValueSetter<Appointment> onSendReminder;
  final ValueSetter<String> onMakeCall;

  const ClientProfileTab({
    super.key,
    required this.client,
    this.nextApp,
    required this.onSendReminder,
    required this.onMakeCall,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final safePadding = MediaQuery.paddingOf(context);
    final double totalTopPadding = safePadding.top + 16;
    final double totalBottomPadding =
        safePadding.bottom + kFloatingActionButtonSize + 12 + 16;

    return ListView(
      padding: EdgeInsets.fromLTRB(16, totalTopPadding, 16, totalBottomPadding),
      children: [
        // Contact details card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    radius: 28,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.1),
                    foregroundColor: Theme.of(context).colorScheme.primary,
                    child: Text(
                      client.name.isNotEmpty
                          ? client.name[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                      ),
                    ),
                  ),
                  title: Text(
                    client.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  subtitle: Text(
                    client.phone,
                    style: const TextStyle(fontSize: 15),
                  ),
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => onMakeCall(client.phone),
                        icon: const Icon(Icons.call),
                        label: const Text('Позвонить'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Reminder widget if has upcoming appointment
        if (nextApp != null) ...[
          Card(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.notifications_active,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Ближайшая запись',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${AppHelpers.formatDate(nextApp!.dateTime)} в ${AppHelpers.formatTime(nextApp!.dateTime)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => onSendReminder(nextApp!),
                      icon: const Icon(Icons.message),
                      label: const Text('Отправить напоминание'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // General Info (Visits, total spent, Birthday)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Сводная информация',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 16),
                _buildInfoRow(
                  Icons.cake_outlined,
                  'День рождения',
                  client.birthday != null
                      ? DateFormat(
                          'd MMMM yyyy',
                          'ru_RU',
                        ).format(DateTime.parse(client.birthday!))
                      : 'Не указан',
                ),
                const SizedBox(height: 12),
                _buildInfoRow(
                  Icons.event_available,
                  'Всего визитов',
                  '${client.totalVisits}',
                ),
                const SizedBox(height: 12),
                _buildInfoRow(
                  Icons.account_balance_wallet_outlined,
                  'Всего оплачено',
                  AppHelpers.formatCurrency(client.totalSpent),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Nail characteristics notes
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Особенности ногтей и предпочтения',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 12),
                Text(
                  client.notes.isNotEmpty
                      ? client.notes
                      : 'Записи отсутствуют. Нажмите кнопку "Редактировать", чтобы добавить детали о форме, типе ногтей, любимых цветах или аллергиях.',
                  style: TextStyle(
                    fontSize: 14,
                    color: client.notes.isNotEmpty
                        ? (isDark ? Colors.white70 : Colors.black87)
                        : Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(color: Colors.grey)),
        const Spacer(),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
