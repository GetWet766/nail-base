import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../appointments/domain/appointment_status.dart';
import '../../../appointments/presentation/providers/appointments_provider.dart';
import '../../../expenses/presentation/providers/expenses_provider.dart';
import '../../../services/presentation/providers/services_provider.dart';
import '../../../services/domain/service_model.dart';

class DashboardStats {
  final double incomeToday;
  final double incomeWeek;
  final double incomeMonth;
  final int proceduresToday;
  final int proceduresWeek;
  final int proceduresMonth;
  final double expensesToday;
  final double expensesWeek;
  final double expensesMonth;
  final List<ServicePopularity> topServices;

  DashboardStats({
    required this.incomeToday,
    required this.incomeWeek,
    required this.incomeMonth,
    required this.proceduresToday,
    required this.proceduresWeek,
    required this.proceduresMonth,
    required this.expensesToday,
    required this.expensesWeek,
    required this.expensesMonth,
    required this.topServices,
  });
}

class ServicePopularity {
  final String name;
  final int count;
  final double totalRevenue;

  ServicePopularity({
    required this.name,
    required this.count,
    required this.totalRevenue,
  });
}

final dashboardStatsProvider = Provider<DashboardStats>((ref) {
  final appointments = ref.watch(appointmentsProvider);
  final expenses = ref.watch(expensesProvider);
  final services = ref.watch(servicesProvider);

  final now = DateTime.now();
  final startOfToday = DateTime(now.year, now.month, now.day);
  
  // Start of this week (Monday)
  final daysToSubtract = now.weekday - 1;
  final startOfWeek = DateTime(now.year, now.month, now.day).subtract(Duration(days: daysToSubtract));
  
  // Start of this month
  final startOfMonth = DateTime(now.year, now.month, 1);

  // Income calculations (completed appointments only)
  double incomeToday = 0;
  double incomeWeek = 0;
  double incomeMonth = 0;

  int proceduresToday = 0;
  int proceduresWeek = 0;
  int proceduresMonth = 0;

  // Track service counts and revenue
  final Map<String, int> serviceCountMap = {};
  final Map<String, double> serviceRevenueMap = {};

  for (final app in appointments) {
    if (app.status == AppointmentStatus.completed) {
      final netPrice = app.totalPrice - app.discount;
      final appDate = DateTime(app.dateTime.year, app.dateTime.month, app.dateTime.day);

      // Today
      if (appDate.isAtSameMomentAs(startOfToday)) {
        incomeToday += netPrice;
        proceduresToday++;
      }
      // Week
      if (appDate.isAfter(startOfWeek.subtract(const Duration(seconds: 1)))) {
        incomeWeek += netPrice;
        proceduresWeek++;
      }
      // Month
      if (appDate.isAfter(startOfMonth.subtract(const Duration(seconds: 1)))) {
        incomeMonth += netPrice;
        proceduresMonth++;
      }

      // Add to popularities
      for (final sId in app.serviceIds) {
        serviceCountMap[sId] = (serviceCountMap[sId] ?? 0) + 1;
        // Calculate proportionate revenue for this service
        final serviceDetails = services.firstWhere((s) => s.id == sId, orElse: () => services.isNotEmpty ? services.first : Service(id: '', name: '', durationMinutes: 0, price: 0));
        serviceRevenueMap[sId] = (serviceRevenueMap[sId] ?? 0) + (serviceDetails.price);
      }
    }
  }

  // Expenses calculations
  double expensesToday = 0;
  double expensesWeek = 0;
  double expensesMonth = 0;

  for (final exp in expenses) {
    final expDate = DateTime(exp.date.year, exp.date.month, exp.date.day);
    if (expDate.isAtSameMomentAs(startOfToday)) {
      expensesToday += exp.amount;
    }
    if (expDate.isAfter(startOfWeek.subtract(const Duration(seconds: 1)))) {
      expensesWeek += exp.amount;
    }
    if (expDate.isAfter(startOfMonth.subtract(const Duration(seconds: 1)))) {
      expensesMonth += exp.amount;
    }
  }

  // Generate top services lists
  final List<ServicePopularity> topServices = [];
  serviceCountMap.forEach((sId, count) {
    final service = services.firstWhere((s) => s.id == sId, orElse: () => Service(id: sId, name: 'Неизвестная услуга', durationMinutes: 0, price: 0));
    topServices.add(
      ServicePopularity(
        name: service.name,
        count: count,
        totalRevenue: serviceRevenueMap[sId] ?? 0,
      ),
    );
  });

  // Sort by count descending
  topServices.sort((a, b) => b.count.compareTo(a.count));

  return DashboardStats(
    incomeToday: incomeToday,
    incomeWeek: incomeWeek,
    incomeMonth: incomeMonth,
    proceduresToday: proceduresToday,
    proceduresWeek: proceduresWeek,
    proceduresMonth: proceduresMonth,
    expensesToday: expensesToday,
    expensesWeek: expensesWeek,
    expensesMonth: expensesMonth,
    topServices: topServices.take(5).toList(),
  );
});
