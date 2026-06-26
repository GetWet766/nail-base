import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../appointments/presentation/providers/appointments_provider.dart';
import '../../../clients/presentation/providers/clients_provider.dart';
import '../../../services/presentation/providers/services_provider.dart';
import '../../presentation/providers/dashboard_provider.dart';
import '../widgets/dashboard_quick_actions.dart';
import '../widgets/dashboard_stats_board.dart';
import '../widgets/dashboard_today_schedule.dart';
import '../../../updates/presentation/providers/update_provider.dart';
import '../../../updates/presentation/widgets/update_dialog.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  String _statsPeriod = 'month'; // 'today', 'week', 'month'

  @override
  void initState() {
    super.initState();
    // Silent check on app start
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(updateProvider.notifier).checkForUpdates(silent: true).then((_) {
        if (!mounted) return;
        final updateState = ref.read(updateProvider);
        updateState.whenData((updateInfo) {
          if (updateInfo != null && updateInfo.hasUpdate && mounted) {
            showDialog(
              context: context,
              builder: (context) => UpdateDialog(updateInfo: updateInfo),
            );
          }
        });
      });
    });
  }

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
    }).toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

    // Get latest portfolio images (completed with photos)
    final latestPhotos = appointments
        .where((a) => a.status == 'completed' && a.photoPaths.isNotEmpty)
        .expand((a) => a.photoPaths)
        .take(6)
        .toList();

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('NailBase • Аналитика'),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: () {
              ref.read(themeModeProvider.notifier).toggleTheme();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
        children: [
          // Filter Row for Stats Period
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildPeriodSegment('today', 'Сегодня'),
              const SizedBox(width: 8),
              _buildPeriodSegment('week', 'Неделя'),
              const SizedBox(width: 8),
              _buildPeriodSegment('month', 'Месяц'),
            ],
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
          const SizedBox(height: 24),

          // Top Services list
          if (stats.topServices.isNotEmpty) ...[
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

  Widget _buildPeriodSegment(String key, String label) {
    final isSelected = _statsPeriod == key;
    final primary = Theme.of(context).colorScheme.primary;

    return GestureDetector(
      onTap: () {
        setState(() {
          _statsPeriod = key;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.transparent : primary.withOpacity(0.3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : primary,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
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
                    backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.12),
                    child: Text('${idx + 1}', style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(pop.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w500)),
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
              label: const Text('Закрыть', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
