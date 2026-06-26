import 'package:hive_flutter/hive_flutter.dart';
import '../../features/clients/domain/client_model.dart';
import '../../features/services/domain/service_model.dart';
import '../../features/appointments/domain/appointment_model.dart';
import '../../features/expenses/domain/expense_model.dart';

class HiveService {
  static const String _clientsBoxName = 'clients';
  static const String _servicesBoxName = 'services';
  static const String _appointmentsBoxName = 'appointments';
  static const String _expensesBoxName = 'expenses';
  static const String _settingsBoxName = 'settings';

  late Box _clientsBox;
  late Box _servicesBox;
  late Box _appointmentsBox;
  late Box _expensesBox;
  late Box _settingsBox;

  Future<void> init() async {
    await Hive.initFlutter();
    
    _clientsBox = await Hive.openBox(_clientsBoxName);
    _servicesBox = await Hive.openBox(_servicesBoxName);
    _appointmentsBox = await Hive.openBox(_appointmentsBoxName);
    _expensesBox = await Hive.openBox(_expensesBoxName);
    _settingsBox = await Hive.openBox(_settingsBoxName);

    // Populate initial settings if empty
    if (_settingsBox.get('message_template') == null) {
      await _settingsBox.put(
        'message_template',
        'Привет, {name}! Напоминаю, что ты записана на маникюр {date} в {time}. Жду тебя!',
      );
    }
  }

  // --- CLIENTS ---
  List<Client> getClients() {
    return _clientsBox.values
        .map((e) => Client.fromMap(Map<dynamic, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> saveClient(Client client) async {
    await _clientsBox.put(client.id, client.toMap());
  }

  Future<void> deleteClient(String id) async {
    await _clientsBox.delete(id);
  }

  // --- SERVICES ---
  List<Service> getServices() {
    // If empty, pre-populate with common defaults
    if (_servicesBox.isEmpty) {
      final defaults = [
        Service(id: '1', name: 'Маникюр с покрытием гель-лак', durationMinutes: 120, price: 1800.0),
        Service(id: '2', name: 'Наращивание ногтей', durationMinutes: 180, price: 2500.0),
        Service(id: '3', name: 'Снятие + Маникюр без покрытия', durationMinutes: 60, price: 1000.0),
        Service(id: '4', name: 'Педикюр', durationMinutes: 90, price: 2200.0),
        Service(id: '5', name: 'Дизайн ногтей (френч/рисунки)', durationMinutes: 30, price: 500.0),
      ];
      for (var s in defaults) {
        _servicesBox.put(s.id, s.toMap());
      }
    }
    return _servicesBox.values
        .map((e) => Service.fromMap(Map<dynamic, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> saveService(Service service) async {
    await _servicesBox.put(service.id, service.toMap());
  }

  Future<void> deleteService(String id) async {
    await _servicesBox.delete(id);
  }

  // --- APPOINTMENTS ---
  List<Appointment> getAppointments() {
    return _appointmentsBox.values
        .map((e) => Appointment.fromMap(Map<dynamic, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> saveAppointment(Appointment appointment) async {
    await _appointmentsBox.put(appointment.id, appointment.toMap());
  }

  Future<void> deleteAppointment(String id) async {
    await _appointmentsBox.delete(id);
  }

  // --- EXPENSES ---
  List<Expense> getExpenses() {
    return _expensesBox.values
        .map((e) => Expense.fromMap(Map<dynamic, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> saveExpense(Expense expense) async {
    await _expensesBox.put(expense.id, expense.toMap());
  }

  Future<void> deleteExpense(String id) async {
    await _expensesBox.delete(id);
  }

  // --- SETTINGS ---
  String getMessageTemplate() {
    return _settingsBox.get('message_template') as String;
  }

  Future<void> saveMessageTemplate(String template) async {
    await _settingsBox.put('message_template', template);
  }

  bool getIsDarkTheme() {
    return _settingsBox.get('dark_theme', defaultValue: true) as bool;
  }

  Future<void> saveIsDarkTheme(bool isDark) async {
    await _settingsBox.put('dark_theme', isDark);
  }

  String getGithubRepoUrl() {
    return _settingsBox.get('github_repo_url', defaultValue: 'GetWet766/nail-base') as String;
  }

  Future<void> saveGithubRepoUrl(String url) async {
    await _settingsBox.put('github_repo_url', url);
  }
}
