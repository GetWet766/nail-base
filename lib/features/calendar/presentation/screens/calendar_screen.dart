import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../../core/utils/helpers.dart';
import '../../../appointments/domain/appointment_model.dart';
import '../../../appointments/presentation/providers/appointments_provider.dart';
import '../../../clients/domain/client_model.dart';
import '../../../clients/presentation/providers/clients_provider.dart';
import '../../../services/domain/service_model.dart';
import '../../../services/presentation/providers/services_provider.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();

  List<Appointment> _getEventsForDay(DateTime day, List<Appointment> appointments) {
    return appointments.where((a) {
      return a.dateTime.year == day.year &&
             a.dateTime.month == day.month &&
             a.dateTime.day == day.day;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final appointments = ref.watch(appointmentsProvider);
    final selectedDate = ref.watch(selectedCalendarDateProvider);
    final dailyAppointments = ref.watch(appointmentsForSelectedDateProvider);
    
    final clients = ref.watch(clientsProvider);
    final services = ref.watch(servicesProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Календарь записей'),
      ),
      body: Column(
        children: [
          // Format Selector ChoiceChips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildFormatChip(CalendarFormat.month, 'Месяц'),
                _buildFormatChip(CalendarFormat.twoWeeks, '2 недели'),
                _buildFormatChip(CalendarFormat.week, 'Неделя'),
              ],
            ),
          ),
          
          // Calendar Widget
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: TableCalendar<Appointment>(
                locale: 'ru_RU',
                firstDay: DateTime.now().subtract(const Duration(days: 365)),
                lastDay: DateTime.now().add(const Duration(days: 365)),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                startingDayOfWeek: StartingDayOfWeek.monday,
                selectedDayPredicate: (day) => isSameDay(selectedDate, day),
                eventLoader: (day) => _getEventsForDay(day, appointments),
                headerStyle: HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                calendarStyle: CalendarStyle(
                  selectedDecoration: BoxDecoration(
                    color: primaryColor,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  markerDecoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondary,
                    shape: BoxShape.circle,
                  ),
                  markersMaxCount: 3,
                ),
                onDaySelected: (selectedDay, focusedDay) {
                  ref.read(selectedCalendarDateProvider.notifier).state = selectedDay;
                  setState(() {
                    _focusedDay = focusedDay;
                  });
                },
                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                },
              ),
            ),
          ),
          
          // Selection header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
            child: Row(
              children: [
                Text(
                  'Записи на ${AppHelpers.formatShortDate(selectedDate)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const Spacer(),
                Text(
                  '${dailyAppointments.length} сеанс(ов)',
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Daily Appointments Feed
          Expanded(
            child: dailyAppointments.isEmpty
                ? const Center(
                    child: Text(
                      'Нет записей на этот день.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: dailyAppointments.length,
                    itemBuilder: (context, index) {
                      final app = dailyAppointments[index];
                      
                      // Match client
                      final client = clients.firstWhere(
                        (c) => c.id == app.clientId,
                        orElse: () => Client(id: '', name: 'Удаленный клиент', phone: '', notes: ''),
                      );

                      // Match services names
                      final appServicesNames = app.serviceIds.map((sid) {
                        return services.firstWhere((s) => s.id == sid, orElse: () => Service(id: '', name: 'Услуга', durationMinutes: 0, price: 0)).name;
                      }).join(', ');

                      // Check for status details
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
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(24),
                            onTap: () {
                              context.push('/appointments/edit', extra: {'appointment': app});
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Row(
                                children: [
                                  // Time block
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        AppHelpers.formatTime(app.dateTime),
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: statusColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 16),
                                  const VerticalDivider(width: 1),
                                  const SizedBox(width: 16),
                                  
                                  // Main info block
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        GestureDetector(
                                          onTap: () {
                                            if (client.id.isNotEmpty) {
                                              context.push('/client-detail', extra: client);
                                            }
                                          },
                                          child: Text(
                                            client.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              decoration: TextDecoration.underline,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          appServicesNames,
                                          style: const TextStyle(fontSize: 13, color: Colors.grey),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        if (app.notes.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            'Заметка: ${app.notes}',
                                            style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  
                                  // Price
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        AppHelpers.formatCurrency(app.totalPrice - app.discount),
                                        style: TextStyle(
                                          color: Theme.of(context).colorScheme.primary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                      if (app.photoPaths.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const Icon(Icons.image, size: 14, color: Colors.grey),
                                            const SizedBox(width: 2),
                                            Text(
                                              '${app.photoPaths.length}',
                                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'calendar_fab',
        onPressed: () {
          // Pre-fill with the selected date in the calendar!
          final prefilledDate = DateTime(
            selectedDate.year,
            selectedDate.month,
            selectedDate.day,
            DateTime.now().hour + 1,
            0,
          );
          context.push('/appointments/add', extra: {
            'initialDate': prefilledDate,
          });
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFormatChip(CalendarFormat format, String label) {
    final isSelected = _calendarFormat == format;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) {
        if (val) {
          setState(() {
            _calendarFormat = format;
          });
        }
      },
    );
  }
}
