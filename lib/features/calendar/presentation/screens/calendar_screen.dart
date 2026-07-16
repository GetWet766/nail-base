import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m3e_core/m3e_core.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:nail_base/features/calendar/presentation/widgets/calendar_widget.dart';
import 'package:nail_base/features/calendar/presentation/widgets/format_calendar_selector.dart';
import 'package:nail_base/shared/widgets/xr_app_bar.dart';
import 'package:nail_base/shared/widgets/xr_navigation_bar.dart';
import '../../../../core/utils/helpers.dart';
import '../../../appointments/domain/appointment_status.dart';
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
  SelectorFormats _calendarFormat = SelectorFormats.month;
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  AppointmentStatus? _selectedStatusFilter; // null — все
  TimeOfDay? _startTimeFilter;
  TimeOfDay? _endTimeFilter;

  void _clearTimeFilter() {
    setState(() {
      _startTimeFilter = null;
      _endTimeFilter = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appointments = ref.watch(appointmentsProvider);
    final selectedDate = ref.watch(selectedCalendarDateProvider);
    final dailyAppointments = ref.watch(appointmentsForSelectedDateProvider);

    final clients = ref.watch(clientsProvider);
    final services = ref.watch(servicesProvider);

    final safePadding = MediaQuery.paddingOf(context);
    const appBarHeight = kAppBarHeight + 8;
    final double totalTopPadding = safePadding.top + appBarHeight + 16;
    const double navigationBarHeight = kNavigationBarHeight + 8;
    final double totalBottomPadding =
        safePadding.bottom +
        navigationBarHeight +
        16 +
        kFloatingActionButtonSize +
        16;

    final theme = Theme.of(context);

    final filteredAppointments = dailyAppointments.where((app) {
      // 1. Фильтр по статусу
      if (_selectedStatusFilter != null &&
          app.status != _selectedStatusFilter) {
        return false;
      }

      // 2. Фильтр по времени
      if (_startTimeFilter != null && _endTimeFilter != null) {
        final appTime = TimeOfDay.fromDateTime(app.dateTime);

        // Переводим в минуты для удобного сравнения
        final appMinutes = appTime.hour * 60 + appTime.minute;
        final startMinutes =
            _startTimeFilter!.hour * 60 + _startTimeFilter!.minute;
        final endMinutes = _endTimeFilter!.hour * 60 + _endTimeFilter!.minute;

        if (appMinutes < startMinutes || appMinutes > endMinutes) {
          return false;
        }
      }

      return true;
    }).toList();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const XrAppBar(title: Text('Календарь записей')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          totalTopPadding,
          16,
          totalBottomPadding,
        ),
        children: [
          FormatCalendarSelector(
            selectedFormat: _calendarFormat,
            onFormatChanged: (format) {
              setState(() {
                _calendarFormat = format;
              });
            },
          ),

          const SizedBox(height: 16),

          CalendarWidget(
            selectedDate: selectedDate,
            focusedDate: _focusedDay,
            calendarFormat: _calendarFormat.format,
            events: appointments,
            onDaySelected: (day, focusedDay) {
              ref.read(selectedCalendarDateProvider.notifier).state = day;
              setState(() {
                _focusedDay = focusedDay;
              });
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
          ),

          const SizedBox(height: 16),

          M3EExpandableCardColumn(
            style: M3EExpandableStyle(
              color: theme.colorScheme.surfaceContainer,
            ),
            data: [
              M3EExpandableData(
                title: 'Фильтры записей',
                leading: Icon(
                  Symbols.filter_alt_rounded,
                  fill: 1,
                  color: theme.colorScheme.primary,
                ),
                bodyBuilder: (context) => Column(
                  children: [
                    M3EToggleButtonGroup(
                      decoration: M3EToggleButtonDecoration(
                        backgroundColor: WidgetStateColor.resolveWith((states) {
                          if (states.contains(WidgetState.selected)) {
                            return theme.colorScheme.primary;
                          }
                          return theme.colorScheme.surface;
                        }),
                      ),
                      selectedIndex: _selectedStatusFilter == null
                          ? 0
                          : AppointmentStatus.values.indexOf(
                                  _selectedStatusFilter!,
                                ) +
                                1,
                      onSelectedIndexChanged: (value) {
                        if (value == null) return;
                        if (value == 0) {
                          setState(() {
                            _selectedStatusFilter = null;
                          });
                          return;
                        }
                        setState(() {
                          _selectedStatusFilter = AppointmentStatus.values
                              .elementAt(value - 1);
                        });
                      },
                      actions: [
                        const M3EToggleButtonGroupAction(label: Text('Все')),
                        ...AppointmentStatus.values.map((status) {
                          return M3EToggleButtonGroupAction(
                            label: Text(status.historyLabel),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Фильтр по времени
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final time = await showTimePicker(
                                context: context,
                                initialTime:
                                    _startTimeFilter ??
                                    const TimeOfDay(hour: 9, minute: 0),
                                helpText: 'Время ОТ',
                              );
                              if (time != null) {
                                setState(() => _startTimeFilter = time);
                                // Если конечное время не выбрано, ставим по умолчанию +2 часа
                                if (_endTimeFilter == null) {
                                  setState(
                                    () => _endTimeFilter = TimeOfDay(
                                      hour: (time.hour + 2) % 24,
                                      minute: time.minute,
                                    ),
                                  );
                                }
                              }
                            },
                            icon: const Icon(
                              Icons.access_time_rounded,
                              size: 16,
                            ),
                            label: Text(
                              _startTimeFilter != null
                                  ? 'С: ${_startTimeFilter!.format(context)}'
                                  : 'Время с...',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final time = await showTimePicker(
                                context: context,
                                initialTime:
                                    _endTimeFilter ??
                                    const TimeOfDay(hour: 18, minute: 0),
                                helpText: 'Время ДО',
                              );
                              if (time != null)
                                setState(() => _endTimeFilter = time);
                            },
                            icon: const Icon(
                              Icons.access_time_rounded,
                              size: 16,
                            ),
                            label: Text(
                              _endTimeFilter != null
                                  ? 'До: ${_endTimeFilter!.format(context)}'
                                  : 'Время до...',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ),
                        if (_startTimeFilter != null || _endTimeFilter != null)
                          IconButton(
                            onPressed: _clearTimeFilter,
                            icon: const Icon(
                              Icons.clear_rounded,
                              color: Colors.redAccent,
                            ),
                            tooltip: 'Сбросить время',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Изменяем строку заголовка — теперь считаем из filteredAppointments
          Row(
            children: [
              Text(
                'Записи на ${AppHelpers.formatShortDate(selectedDate)}',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${filteredAppointments.length} сеанс(ов)', // Подсчет отфильтрованных
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          M3ECardColumn(
            color: theme.colorScheme.surfaceContainer,
            outerRadius: 16,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            emptyBuilder: const Center(
              child: Text(
                'Нет записей на этот день.',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            onTap: (index) {
              final app = filteredAppointments[index];
              context.push('/appointments/edit', extra: {'appointment': app});
            },
            children: filteredAppointments.map((app) {
              // Match client
              final client = clients.firstWhere(
                (c) => c.id == app.clientId,
                orElse: () => Client(
                  id: '',
                  name: 'Удаленный клиент',
                  phone: '',
                  notes: '',
                ),
              );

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

              // Check for status details
              final statusColor = app.status.color;
              final statusText = app.status.historyLabel;

              return Row(
                children: [
                  // Time block
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () {
                        if (client.id.isNotEmpty) {
                          context.push('/client-detail', extra: client);
                        }
                      },
                      child: Ink(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: theme.colorScheme.primary,
                        ),
                        child: Icon(
                          Symbols.person_rounded,
                          color: theme.colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Main info block
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                client.name,
                                overflow: .ellipsis,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: theme.colorScheme.onSurface,
                                  fontWeight: .w500,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: ShapeDecoration(
                                color: statusColor.withAlpha(25),
                                shape: StadiumBorder(
                                  side: BorderSide(
                                    color: statusColor.withAlpha(100),
                                    width: 1,
                                  ),
                                ),
                              ),
                              child: Text(
                                statusText,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: statusColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          appServicesNames,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (app.notes.isNotEmpty) ...[
                          Text(
                            'Заметка: ${app.notes}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        if (app.photoPaths.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(
                                Icons.image,
                                size: 14,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                '${app.photoPaths.length}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Price
                  Column(
                    crossAxisAlignment: .end,
                    children: [
                      Text(
                        AppHelpers.formatTime(app.dateTime),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        AppHelpers.formatCurrency(
                          app.totalPrice - app.discount,
                        ),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: .bold,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
      floatingActionButtonLocation: const XrFabLocation(),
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
          context.push(
            '/appointments/add',
            extra: {'initialDate': prefilledDate},
          );
        },
        child: const Icon(Symbols.add_rounded),
      ),
    );
  }
}
