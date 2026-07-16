import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/database_provider.dart';
import '../../../clients/presentation/providers/clients_provider.dart';
import '../../../clients/domain/client_model.dart';
import '../../../services/presentation/providers/services_provider.dart';
import '../../../services/domain/service_model.dart';
import '../../domain/appointment_model.dart';
import '../../domain/appointment_status.dart';

final appointmentsProvider = StateNotifierProvider<AppointmentsNotifier, List<Appointment>>((ref) {
  return AppointmentsNotifier(ref);
});

class AppointmentsNotifier extends StateNotifier<List<Appointment>> {
  final Ref _ref;
  final _uuid = const Uuid();

  AppointmentsNotifier(this._ref) : super([]) {
    _loadAppointments();
  }

  void _loadAppointments() {
    final hiveService = _ref.read(hiveServiceProvider);
    state = hiveService.getAppointments();
  }

  // Calculate the total duration in minutes of an appointment based on its service IDs
  int calculateAppointmentDuration(List<String> serviceIds) {
    final services = _ref.read(servicesProvider);
    int total = 0;
    for (final sid in serviceIds) {
      final s = services.firstWhere((element) => element.id == sid, 
          orElse: () => Service(id: '', name: '', durationMinutes: 30, price: 0));
      total += s.durationMinutes;
    }
    return total > 0 ? total : 30; // default to 30 mins if empty
  }

  // Check for any conflicting appointments
  Appointment? findConflict(DateTime dateTime, List<String> serviceIds, {String? excludeId}) {
    final duration = calculateAppointmentDuration(serviceIds);
    final start = dateTime;
    final end = dateTime.add(Duration(minutes: duration));

    for (final app in state) {
      if (app.id == excludeId || app.status == AppointmentStatus.cancelled) continue;
      
      final appDuration = calculateAppointmentDuration(app.serviceIds);
      final appStart = app.dateTime;
      final appEnd = app.dateTime.add(Duration(minutes: appDuration));

      // Overlap formula: start1 < end2 && start2 < end1
      if (start.isBefore(appEnd) && appStart.isBefore(end)) {
        return app;
      }
    }
    return null;
  }

  Future<void> addAppointment({
    required String clientId,
    required List<String> serviceIds,
    required DateTime dateTime,
    required double totalPrice,
    required double discount,
    required AppointmentStatus status,
    required String notes,
    required List<String> photoPaths,
  }) async {
    final hiveService = _ref.read(hiveServiceProvider);
    final notificationService = _ref.read(notificationServiceProvider);

    final appointment = Appointment(
      id: _uuid.v4(),
      clientId: clientId,
      serviceIds: serviceIds,
      dateTime: dateTime,
      totalPrice: totalPrice,
      discount: discount,
      status: status,
      notes: notes,
      photoPaths: photoPaths,
    );

    // Save to Hive
    await hiveService.saveAppointment(appointment);
    state = [...state, appointment];

    // Schedule local push notification
    if (status == AppointmentStatus.scheduled) {
      final clients = _ref.read(clientsProvider);
      final client = clients.firstWhere((c) => c.id == clientId, orElse: () => Client(id: '', name: 'Клиент', phone: '', notes: ''));
      await notificationService.scheduleAppointmentNotification(
        id: appointment.id,
        clientName: client.name,
        appointmentTime: dateTime,
      );
    }

    // Update client stats if complete
    if (status == AppointmentStatus.completed) {
      final netPrice = totalPrice - discount;
      await _ref.read(clientsProvider.notifier).updateClientStats(clientId, netPrice, 1);
    }
  }

  Future<void> updateAppointment(Appointment updated) async {
    final hiveService = _ref.read(hiveServiceProvider);
    final notificationService = _ref.read(notificationServiceProvider);

    // Find old version to compare stats changes and status changes
    final oldIndex = state.indexWhere((a) => a.id == updated.id);
    if (oldIndex == -1) return;
    final old = state[oldIndex];

    await hiveService.saveAppointment(updated);
    state = [
      for (final a in state)
        if (a.id == updated.id) updated else a
    ];

    // Manage Push Notification
    if (updated.status == AppointmentStatus.scheduled) {
      final clients = _ref.read(clientsProvider);
      final client = clients.firstWhere((c) => c.id == updated.clientId, orElse: () => Client(id: '', name: 'Клиент', phone: '', notes: ''));
      
      // Update schedule or recreate
      await notificationService.cancelNotification(updated.id);
      await notificationService.scheduleAppointmentNotification(
        id: updated.id,
        clientName: client.name,
        appointmentTime: updated.dateTime,
      );
    } else {
      // Cancel reminder if completed or cancelled
      await notificationService.cancelNotification(updated.id);
    }

    // Manage Client Statistics
    final clientNotifier = _ref.read(clientsProvider.notifier);
    
    // Reverse old values if previously completed
    if (old.status == AppointmentStatus.completed) {
      final oldNetPrice = old.totalPrice - old.discount;
      await clientNotifier.updateClientStats(old.clientId, -oldNetPrice, -1);
    }

    // Apply new values if newly completed
    if (updated.status == AppointmentStatus.completed) {
      final newNetPrice = updated.totalPrice - updated.discount;
      await clientNotifier.updateClientStats(updated.clientId, newNetPrice, 1);
    }
  }

  Future<void> deleteAppointment(String id) async {
    final hiveService = _ref.read(hiveServiceProvider);
    final notificationService = _ref.read(notificationServiceProvider);

    final appointmentIndex = state.indexWhere((a) => a.id == id);
    if (appointmentIndex == -1) return;
    final app = state[appointmentIndex];

    await hiveService.deleteAppointment(id);
    await notificationService.cancelNotification(id);
    state = state.where((element) => element.id != id).toList();

    // Reverse stats if completed
    if (app.status == AppointmentStatus.completed) {
      final netPrice = app.totalPrice - app.discount;
      await _ref.read(clientsProvider.notifier).updateClientStats(app.clientId, -netPrice, -1);
    }
  }
}

// Date-filtered Appointments Providers
final selectedCalendarDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

final appointmentsForSelectedDateProvider = Provider<List<Appointment>>((ref) {
  final appointments = ref.watch(appointmentsProvider);
  final selectedDate = ref.watch(selectedCalendarDateProvider);
  
  final filtered = appointments.where((a) {
    return a.dateTime.year == selectedDate.year &&
           a.dateTime.month == selectedDate.month &&
           a.dateTime.day == selectedDate.day;
  }).toList();

  // Sort chronologically by hour/minute
  filtered.sort((a, b) => a.dateTime.compareTo(b.dateTime));
  return filtered;
});
