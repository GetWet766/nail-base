import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m3e_core/m3e_core.dart';
import 'package:nail_base/shared/widgets/xr_app_bar.dart';
import 'package:nail_base/shared/widgets/xr_navigation_bar.dart';
import '../../../appointments/domain/appointment_status.dart';
import '../../../appointments/presentation/providers/appointments_provider.dart';
import '../../../clients/presentation/providers/clients_provider.dart';
import '../../../services/presentation/providers/services_provider.dart';
import '../../presentation/providers/dashboard_provider.dart';
import '../widgets/dashboard_quick_actions.dart';
import '../widgets/dashboard_stats_board.dart';
import '../widgets/dashboard_today_schedule.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  String _statsPeriod = 'month'; // 'today', 'week', 'month'

  @override
  Widget build(BuildContext context) {
    final stats = ref.watch(dashboardStatsProvider);
    final appointments = ref.watch(appointmentsProvider);
    final clients = ref.watch(clientsProvider);
    final services = ref.watch(servicesProvider);

    // Get today's appointments
    final now = DateTime.now();
    final todayApps = appointments.where((a) {
      return a.dateTime.year == now.year &&
          a.dateTime.month == now.month &&
          a.dateTime.day == now.day;
    }).toList()..sort((a, b) => a.dateTime.compareTo(b.dateTime));

    // Get latest portfolio images (completed with photos)
    final latestPhotos = appointments
        .where(
          (a) =>
              a.status == AppointmentStatus.completed &&
              a.photoPaths.isNotEmpty,
        )
        .expand((a) => a.photoPaths)
        .take(6)
        .toList();

    final safePadding = MediaQuery.paddingOf(context);
    const appBarHeight = kAppBarHeight + 8;
    final double totalTopPadding = safePadding.top + appBarHeight + 16;
    const double navigationBarHeight = kNavigationBarHeight + 8;
    final double totalBottomPadding =
        safePadding.bottom + navigationBarHeight + 16;

    const periods = ['today', 'week', 'month'];
    const periodLabels = ['Сегодня', 'Неделя', 'Месяц'];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: XrAppBar(
        title: const Text('NailBase • Аналитика'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          totalTopPadding,
          16,
          totalBottomPadding,
        ),
        children: [
          Center(
            child: M3EToggleButtonGroup(
              selectedIndex: periods.indexOf(_statsPeriod),
              onSelectedIndexChanged: (value) {
                switch (value) {
                  case 0:
                    setState(() {
                      _statsPeriod = 'today';
                    });
                    break;
                  case 1:
                    setState(() {
                      _statsPeriod = 'week';
                    });
                    break;
                  case 2:
                    setState(() {
                      _statsPeriod = 'month';
                    });
                    break;
                }
              },
              actions: periods
                  .map(
                    (e) => M3EToggleButtonGroupAction(
                      label: Text(periodLabels[periods.indexOf(e)]),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Core Stats Board
          DashboardStatsBoard(stats: stats, period: _statsPeriod),
          const SizedBox(height: 24),

          // Quick Actions Row
          const Text(
            'Быстрый доступ',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 12),
          const DashboardQuickActions(),
          const SizedBox(height: 24),

          // Today's schedule
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Записи на сегодня',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              TextButton(
                onPressed: () {
                  // Switch to Calendar tab (index 1)
                  context.go('/calendar');
                },
                child: const Text('Все записи'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          DashboardTodaySchedule(
            todayApps: todayApps,
            clientsList: clients,
            servicesList: services,
          ),

          // Top Services list
          if (stats.topServices.isNotEmpty) ...[
            const SizedBox(height: 24),
            const Text(
              'Популярные услуги',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 12),
            _buildPopularServices(stats.topServices),
            const SizedBox(height: 24),
          ],

          // Recent Works portfolio slider
          if (latestPhotos.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Недавние работы',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                TextButton(
                  onPressed: () {
                    context.push('/portfolio');
                  },
                  child: const Text('Все фото'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildRecentWorksSlider(latestPhotos),
          ],
        ],
      ),
    );
  }

  Widget _buildPopularServices(List<ServicePopularity> servicesList) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: List.generate(servicesList.length, (idx) {
            final pop = servicesList[idx];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.12),
                    child: Text(
                      '${idx + 1}',
                      style: TextStyle(
                        fontSize: 10,
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      pop.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${pop.count} раз(а)',
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildRecentWorksSlider(List<String> photoPaths) {
    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: photoPaths.length,
        itemBuilder: (context, idx) {
          final path = photoPaths[idx];
          return Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: GestureDetector(
                onTap: () => _viewPhoto(context, path),
                child: Image.file(
                  File(path),
                  width: 120,
                  height: 120,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _viewPhoto(BuildContext context, String path) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.file(File(path)),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close, color: Colors.white),
              label: const Text(
                'Закрыть',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
