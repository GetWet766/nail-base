import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:nail_base/shared/widgets/glass_container.dart';
import 'package:nail_base/shared/widgets/gradient_fader.dart';
import 'package:nail_base/shared/widgets/step_navigation_row.dart';
import 'package:nail_base/shared/widgets/xr_app_bar.dart';
import 'package:path_provider/path_provider.dart';
import '../../../../core/utils/helpers.dart';
import '../../../clients/domain/client_model.dart';
import '../../../clients/presentation/providers/clients_provider.dart';
import '../../../services/domain/service_model.dart';
import '../../../services/presentation/providers/services_provider.dart';
import '../../domain/appointment_model.dart';
import '../../domain/appointment_status.dart';
import '../providers/appointments_provider.dart';
import '../widgets/client_search_sheet.dart';
import '../widgets/service_selector_card.dart';
import '../widgets/photo_upload_section.dart';
import '../widgets/appointment_date_time_selector.dart';
import '../widgets/appointment_status_selector.dart';
import '../widgets/appointment_pricing_section.dart';

class EditAppointmentScreen extends ConsumerStatefulWidget {
  final Appointment appointment;

  const EditAppointmentScreen({super.key, required this.appointment});

  @override
  ConsumerState<EditAppointmentScreen> createState() =>
      _EditAppointmentScreenState();
}

class _EditAppointmentScreenState extends ConsumerState<EditAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();

  Client? _selectedClient;
  final Set<String> _selectedServiceIds = {};
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  final _priceController = TextEditingController();
  final _discountValueController = TextEditingController();
  final _notesController = TextEditingController();

  AppointmentStatus _status = AppointmentStatus.scheduled;
  String _discountType = 'ruble'; // 'percent', 'ruble', 'finalPrice'
  final List<String> _tempPhotoPaths = [];
  List<String> _savedPhotoPaths = [];

  @override
  void initState() {
    super.initState();
    final app = widget.appointment;
    _status = app.status;
    _selectedDate = app.dateTime;
    _selectedTime = TimeOfDay(
      hour: app.dateTime.hour,
      minute: app.dateTime.minute,
    );
    _priceController.text = app.totalPrice.toString();
    _discountValueController.text = app.discount.toString();
    _notesController.text = app.notes;
    _savedPhotoPaths = List<String>.from(app.photoPaths);
    _selectedServiceIds.addAll(app.serviceIds);

    // Select client after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final clients = ref.read(clientsProvider);
      setState(() {
        final foundClients = clients.where((c) => c.id == app.clientId);
        _selectedClient = foundClients.isNotEmpty ? foundClients.first : null;
      });
    });
  }

  @override
  void dispose() {
    _priceController.dispose();
    _discountValueController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _calculatePrice() {
    // Keep user edits during edit form modifications, but allow reset logic if needed.
  }

  double _getCalculatedDiscount() {
    final basePrice = double.tryParse(_priceController.text) ?? 0.0;
    final val = double.tryParse(_discountValueController.text) ?? 0.0;

    if (_discountType == 'percent') {
      return basePrice * (val / 100);
    } else if (_discountType == 'ruble') {
      return val;
    } else if (_discountType == 'finalPrice') {
      return (basePrice - val).clamp(0.0, double.infinity);
    }
    return 0.0;
  }

  double _getFinalPayablePrice() {
    final basePrice = double.tryParse(_priceController.text) ?? 0.0;
    final discount = _getCalculatedDiscount();
    return (basePrice - discount).clamp(0.0, double.infinity);
  }

  void _selectClient() {
    final clients = ref.read(clientsProvider);
    showModalBottomSheet<Client>(
      context: context,
      isScrollControlled: true,
      builder: (context) => ClientSearchSheet(clients: clients),
    ).then((client) {
      if (client != null) {
        setState(() {
          _selectedClient = client;
        });
      }
    });
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _save() async {
    if (_selectedClient == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Выберите клиента')));
      return;
    }

    if (_selectedServiceIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Выберите хотя бы одну услугу')),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    final appointmentDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    // Double-booking check
    final conflictApp = ref
        .read(appointmentsProvider.notifier)
        .findConflict(
          appointmentDateTime,
          _selectedServiceIds.toList(),
          excludeId: widget.appointment.id,
        );

    if (conflictApp != null && _status == AppointmentStatus.scheduled) {
      final clients = ref.read(clientsProvider);
      final confClient = clients.firstWhere(
        (c) => c.id == conflictApp.clientId,
        orElse: () => Client(id: '', name: 'Мастер', phone: '', notes: ''),
      );

      final proceed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Внимание: Наложение записей!'),
          content: Text(
            'На это время уже записана ${confClient.name} (${AppHelpers.formatTime(conflictApp.dateTime)}). Всё равно сохранить?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(
                'Да, сохранить',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );
      if (proceed != true) return;
    }

    // Copy temp images to documents directory
    final appDir = await getApplicationDocumentsDirectory();
    final List<String> copiedPaths = [..._savedPhotoPaths];
    for (int i = 0; i < _tempPhotoPaths.length; i++) {
      final tempPath = _tempPhotoPaths[i];
      final ext = tempPath.split('.').last;
      final fileName = 'nails_${DateTime.now().millisecondsSinceEpoch}_$i.$ext';
      final file = File(tempPath);
      final newFile = await file.copy('${appDir.path}/$fileName');
      copiedPaths.add(newFile.path);
    }

    final price = double.parse(_priceController.text);
    final finalDiscount = _getCalculatedDiscount();

    await ref
        .read(appointmentsProvider.notifier)
        .updateAppointment(
          widget.appointment.copyWith(
            clientId: _selectedClient!.id,
            serviceIds: _selectedServiceIds.toList(),
            dateTime: appointmentDateTime,
            totalPrice: price,
            discount: finalDiscount,
            status: _status,
            notes: _notesController.text.trim(),
            photoPaths: copiedPaths,
          ),
        );

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = ref.watch(servicesProvider);

    // Calc duration
    int totalDuration = 0;
    for (var sid in _selectedServiceIds) {
      final s = services.firstWhere(
        (e) => e.id == sid,
        orElse: () => Service(id: '', name: '', durationMinutes: 0, price: 0),
      );
      totalDuration += s.durationMinutes;
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: XrAppBar(
        title: const Text('Редактировать запись'),
        actions: [
          IconButton(
            icon: const Icon(Symbols.delete_outline, color: Colors.redAccent),
            onPressed: () {
              ref
                  .read(appointmentsProvider.notifier)
                  .deleteAppointment(widget.appointment.id);
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: Builder(
        builder: (context) {
          final safeArea = MediaQuery.of(context).padding;
          final contentTopPadding = safeArea.top + 16; //AppBar height + padding

          return Stack(
            alignment: AlignmentGeometry.bottomCenter,
            children: [
              Form(
                key: _formKey,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    contentTopPadding,
                    16,
                    MediaQuery.paddingOf(context).bottom + 8 + 64 + 16,
                  ),
                  children: [
                    _buildClientPickerCard(),
                    const SizedBox(height: 16),
                    AppointmentDateTimeSelector(
                      selectedDate: _selectedDate,
                      selectedTime: _selectedTime,
                      onSelectDate: _selectDate,
                      onSelectTime: _selectTime,
                    ),
                    const SizedBox(height: 16),
                    ServiceSelectorCard(
                      selectedServiceIds: _selectedServiceIds,
                      totalDuration: totalDuration,
                      onServiceToggled: (serviceId, isSelected) {
                        setState(() {
                          if (isSelected) {
                            _selectedServiceIds.add(serviceId);
                          } else {
                            _selectedServiceIds.remove(serviceId);
                          }
                          _calculatePrice();
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    AppointmentPricingSection(
                      priceController: _priceController,
                      discountValueController: _discountValueController,
                      discountType: _discountType,
                      finalPrice: _getFinalPayablePrice(),
                      onDiscountTypeChanged: (type) {
                        setState(() {
                          _discountType = type;
                          if (type == 'percent') {
                            _discountValueController.text = '0';
                          } else if (type == 'ruble') {
                            _discountValueController.text = '0';
                          } else if (type == 'finalPrice') {
                            _discountValueController.text =
                                _priceController.text;
                          }
                        });
                      },
                      onChanged: () => setState(() {}),
                    ),
                    const SizedBox(height: 16),
                    AppointmentStatusSelector(
                      status: _status,
                      onStatusChanged: (newStatus) {
                        setState(() {
                          _status = newStatus;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildNotesField(),
                    const SizedBox(height: 16),
                    PhotoUploadSection(
                      savedPhotoPaths: _savedPhotoPaths,
                      tempPhotoPaths: _tempPhotoPaths,
                      onPhotoPicked: (path) {
                        setState(() {
                          _tempPhotoPaths.add(path);
                        });
                      },
                      onPhotoRemoved: (path, isTemp) {
                        setState(() {
                          if (isTemp) {
                            _tempPhotoPaths.remove(path);
                          } else {
                            _savedPhotoPaths.remove(path);
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),
              Stack(
                children: [
                  const GradientFader.bottom(),

                  Padding(
                    padding: EdgeInsets.only(
                      left: 12,
                      right: 12,
                      bottom: MediaQuery.paddingOf(context).bottom + 8,
                    ),
                    child: GlassContainer(
                      child: StepNavigationRow(
                        totalSteps: 1,
                        currentStep: 1,
                        title: 'Проверьте данные',
                        isForwardEnabled: true,
                        onBackPressed: () {
                          context.pop();
                        },
                        onForwardPressed: _save,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildClientPickerCard() {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(
            context,
          ).colorScheme.primary.withOpacity(0.1),
          foregroundColor: Theme.of(context).colorScheme.primary,
          child: const Icon(Icons.person),
        ),
        title: Text(
          _selectedClient == null ? 'Выбрать клиента *' : _selectedClient!.name,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: _selectedClient == null
                ? Theme.of(context).colorScheme.primary
                : null,
          ),
        ),
        subtitle: Text(
          _selectedClient?.phone ?? 'Нажмите, чтобы открыть базу клиентов',
        ),
        trailing: const Icon(Icons.arrow_drop_down),
        onTap: _selectClient,
      ),
    );
  }

  Widget _buildNotesField() {
    return TextFormField(
      controller: _notesController,
      maxLines: 3,
      decoration: const InputDecoration(
        labelText: 'Заметки к визиту',
        prefixIcon: Icon(Icons.notes),
      ),
    );
  }
}
