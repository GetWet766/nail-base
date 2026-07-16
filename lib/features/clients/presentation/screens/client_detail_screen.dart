import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nail_base/shared/widgets/xr_app_bar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../core/utils/helpers.dart';
import '../../../appointments/domain/appointment_model.dart';
import '../../../appointments/domain/appointment_status.dart';
import '../../../appointments/presentation/providers/appointments_provider.dart';
import '../../../services/presentation/providers/services_provider.dart';
import '../../domain/client_model.dart';
import '../providers/clients_provider.dart';
import '../widgets/client_history_tab.dart';
import '../widgets/client_photos_tab.dart';
import '../widgets/client_profile_tab.dart';

class ClientDetailScreen extends ConsumerStatefulWidget {
  final Client client;

  const ClientDetailScreen({super.key, required this.client});

  @override
  ConsumerState<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends ConsumerState<ClientDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _makeCall(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^\d+]'), '');
    final uri = Uri.parse('tel:$cleanPhone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _sendReminder(
    Appointment appointment,
    String templateText,
  ) async {
    final text = AppHelpers.generateReminderMessage(
      template: templateText,
      clientName: widget.client.name,
      dateTime: appointment.dateTime,
    );

    // Trigger native share sheet
    await Share.share(text);
  }

  @override
  Widget build(BuildContext context) {
    // Watch clients state to react to edits
    final clients = ref.watch(clientsProvider);
    final clientIndex = clients.indexWhere((c) => c.id == widget.client.id);

    // If deleted, pop
    if (clientIndex == -1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
      return const SizedBox();
    }

    final currentClient = clients[clientIndex];
    final allAppointments = ref.watch(appointmentsProvider);
    final clientAppointments =
        allAppointments.where((a) => a.clientId == currentClient.id).toList()
          ..sort((a, b) => b.dateTime.compareTo(a.dateTime)); // newest first

    final upcomingAppointments =
        clientAppointments
            .where(
              (a) =>
                  a.status == AppointmentStatus.scheduled &&
                  a.dateTime.isAfter(DateTime.now()),
            )
            .toList()
          ..sort((a, b) => a.dateTime.compareTo(b.dateTime)); // nearest first

    final nextAppointment = upcomingAppointments.isNotEmpty
        ? upcomingAppointments.first
        : null;
    final allServices = ref.watch(servicesProvider);

    // Gather all photos
    final clientPhotos = clientAppointments
        .expand((a) => a.photoPaths)
        .toList();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: XrAppBar(
        title: Text(currentClient.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              context.push('/client-form', extra: currentClient);
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => _confirmDelete(context, currentClient),
          ),
        ],
        bottom: TabBar(
          splashBorderRadius: BorderRadius.circular(16),
          controller: _tabController,
          indicatorColor: Theme.of(context).colorScheme.primary,
          labelColor: Theme.of(context).colorScheme.primary,
          tabs: const [
            Tab(text: 'Профиль', icon: Icon(Icons.person)),
            Tab(text: 'Визиты', icon: Icon(Icons.history)),
            Tab(text: 'Работы', icon: Icon(Icons.photo_library)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Profile & Notes
          ClientProfileTab(
            client: currentClient,
            nextApp: nextAppointment,
            onSendReminder: (appointment) {
              final templateText = ref
                  .read(hiveServiceProvider)
                  .getMessageTemplate();
              _sendReminder(appointment, templateText);
            },
            onMakeCall: _makeCall,
          ),

          // Tab 2: Appointments
          ClientHistoryTab(
            appointments: clientAppointments,
            services: allServices,
            onEditAppointment: (app) {
              context.push('/appointments/edit', extra: {'appointment': app});
            },
            onViewPhoto: (path) => _viewPhoto(context, path),
          ),

          // Tab 3: Photos Grid
          ClientPhotosTab(
            photos: clientPhotos,
            onViewPhoto: (path) => _viewPhoto(context, path),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'client_detail_fab',
        onPressed: () {
          context.push(
            '/appointments/add',
            extra: {'initialClient': currentClient},
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Записать'),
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
              borderRadius: BorderRadius.circular(16),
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

  void _confirmDelete(BuildContext context, Client client) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить клиента?'),
        content: Text(
          'Вы действительно хотите удалить клиента ${client.name}? Это также отменит все будущие записи клиента.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              // Delete client
              ref.read(clientsProvider.notifier).deleteClient(client.id);
              // Clean client's appointments
              final appointments = ref.read(appointmentsProvider);
              final clientApps = appointments
                  .where((a) => a.clientId == client.id)
                  .toList();
              for (var app in clientApps) {
                ref
                    .read(appointmentsProvider.notifier)
                    .deleteAppointment(app.id);
              }
              Navigator.of(context).pop();
            },
            child: const Text('Удалить', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
