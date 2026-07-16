import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:m3e_core/m3e_core.dart';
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
import '../../domain/appointment_status.dart';
import '../providers/appointments_provider.dart';
import '../widgets/client_search_sheet.dart';
import '../widgets/photo_upload_section.dart';
import '../widgets/appointment_date_time_selector.dart';
import '../widgets/appointment_status_selector.dart';
import '../widgets/appointment_pricing_section.dart';

class AddAppointmentScreen extends ConsumerStatefulWidget {
  final Client? initialClient;
  final DateTime? initialDate;

  const AddAppointmentScreen({super.key, this.initialClient, this.initialDate});

  @override
  ConsumerState<AddAppointmentScreen> createState() =>
      _AddAppointmentScreenState();
}

class _AddAppointmentScreenState extends ConsumerState<AddAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();

  int _currentStep = 1;
  Client? _selectedClient;
  final Set<String> _selectedServiceIds = {};
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  final _priceController = TextEditingController();
  final _discountValueController = TextEditingController();
  final _notesController = TextEditingController();

  AppointmentStatus _status = AppointmentStatus.scheduled;
  String _discountType = 'ruble'; // 'percent', 'ruble', 'finalPrice'
  String _serviceSearchQuery = '';

  final List<String> _tempPhotoPaths = [];
  final List<String> _savedPhotoPaths = [];

  @override
  void initState() {
    super.initState();
    _selectedClient = widget.initialClient;
    if (_selectedClient != null) {
      _currentStep = 2;
    }
    _priceController.text = '0';
    _discountValueController.text = '0';

    if (widget.initialDate != null) {
      _selectedDate = DateTime(
        widget.initialDate!.year,
        widget.initialDate!.month,
        widget.initialDate!.day,
      );
      _selectedTime = TimeOfDay(
        hour: widget.initialDate!.hour,
        minute: widget.initialDate!.minute,
      );
    } else {
      final now = DateTime.now();
      _selectedDate = DateTime(now.year, now.month, now.day);
      _selectedTime = TimeOfDay(hour: now.hour + 1, minute: 0);
    }
  }

  @override
  void dispose() {
    _priceController.dispose();
    _discountValueController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _calculatePrice() {
    final services = ref.read(servicesProvider);
    double sum = 0;
    for (var sId in _selectedServiceIds) {
      final s = services.firstWhere(
        (element) => element.id == sId,
        orElse: () => Service(id: '', name: '', durationMinutes: 0, price: 0),
      );
      sum += s.price;
    }
    setState(() {
      _priceController.text = sum.toString();
      // If we are choosing final price, reset the discount value input to match new price or zero it to prevent weird jumps
      if (_discountType == 'finalPrice') {
        _discountValueController.text = sum.toString();
      } else {
        _discountValueController.text = '0';
      }
    });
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
          if (_currentStep == 1) {
            _currentStep = 2;
          }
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
    if (_selectedClient == null || _selectedServiceIds.isEmpty) return;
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
        .findConflict(appointmentDateTime, _selectedServiceIds.toList());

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
        .addAppointment(
          clientId: _selectedClient!.id,
          serviceIds: _selectedServiceIds.toList(),
          dateTime: appointmentDateTime,
          totalPrice: price,
          discount: finalDiscount,
          status: _status,
          notes: _notesController.text.trim(),
          photoPaths: copiedPaths,
        );

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentStep == 1,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        setState(() {
          if (_currentStep > 1) {
            _currentStep--;
          }
        });
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: XrAppBar(
          title: Text(
            _currentStep == 1
                ? 'Выберите клиента'
                : _currentStep == 2
                ? 'Выберите услуги'
                : 'Подтвердите запись',
          ),
          leading: const BackButton(),
          bottom: _currentStep == 2
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(56),
                  child: TextField(
                    onChanged: (val) {
                      setState(() {
                        _serviceSearchQuery = val;
                      });
                    },
                    decoration: const InputDecoration(
                      hintText: 'Поиск по названию услуги...',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                )
              : null,
        ),
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _buildCurrentStepView(),
        ),
      ),
    );
  }

  Widget _buildCurrentStepView() {
    switch (_currentStep) {
      case 1:
        return _buildStep1ClientSelection();
      case 2:
        return _buildStep2ServiceSelection();
      default:
        return _buildStep3AppointmentDetails();
    }
  }

  // --- STEP 1: CLIENT SELECTION ---
  Widget _buildStep1ClientSelection() {
    return Center(
      key: const ValueKey('step1'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Symbols.person_add_alt_rounded,
              // Symbols.person_add_alt_1_rounded,
              size: 80,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.6),
            ),
            const SizedBox(height: 24),
            const Text(
              'Создание новой записи',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'Выберите клиента из базы или создайте нового',
              style: TextStyle(color: Colors.grey, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: _selectClient,
                icon: const Icon(Icons.search_rounded),
                label: const Text(
                  'Выбрать клиента',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- STEP 2: SEARCHABLE SERVICE SELECTION ---
  Widget _buildStep2ServiceSelection() {
    final services = ref.watch(servicesProvider);
    final filtered = services
        .where(
          (s) =>
              s.name.toLowerCase().contains(_serviceSearchQuery.toLowerCase()),
        )
        .toList();

    // Calc duration and sum of selected
    int selectedDuration = 0;
    double selectedSum = 0;
    for (var sId in _selectedServiceIds) {
      final s = services.firstWhere(
        (element) => element.id == sId,
        orElse: () => Service(id: '', name: '', durationMinutes: 0, price: 0),
      );
      selectedDuration += s.durationMinutes;
      selectedSum += s.price;
    }

    return Builder(
      builder: (context) {
        final theme = Theme.of(context);

        final safePadding = MediaQuery.paddingOf(context);
        final double totalTopPadding = safePadding.top + 16;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Column(
            key: const ValueKey('step2'),
            children: [
              filtered.isEmpty
                  ? const Center(child: Text('Услуги не найдены'))
                  : Expanded(
                      child: Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          M3ECardList.builder(
                            listPadding: EdgeInsets.only(
                              top: totalTopPadding,
                              left: 4,
                              right: 4,
                              bottom:
                                  MediaQuery.paddingOf(context).bottom +
                                  8 +
                                  64 +
                                  16,
                            ),
                            color: theme.colorScheme.surfaceContainer,
                            outerRadius: 16,
                            // Большой нижний отступ, чтобы контент списка не прятался под высокой XR-панелью
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            onTap: (index) {
                              final s = filtered[index];
                              final isSelected = _selectedServiceIds.contains(
                                s.id,
                              );
                              setState(() {
                                if (!isSelected) {
                                  _selectedServiceIds.add(s.id);
                                } else {
                                  _selectedServiceIds.remove(s.id);
                                }
                                _calculatePrice();
                              });
                            },
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final s = filtered[index];
                              final isSelected = _selectedServiceIds.contains(
                                s.id,
                              );

                              return Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          s.name,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                                color: theme
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),
                                        Text(
                                          '${s.durationMinutes} мин. • ${AppHelpers.formatCurrency(s.price)}',
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: theme
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Checkbox(
                                    value: isSelected,
                                    onChanged: (val) {
                                      setState(() {
                                        if (val == true) {
                                          _selectedServiceIds.add(s.id);
                                        } else {
                                          _selectedServiceIds.remove(s.id);
                                        }
                                        _calculatePrice();
                                      });
                                    },
                                  ),
                                ],
                              );
                            },
                          ),

                          // --- Монолитная Парящая XR-Панель Управления ---
                          Stack(
                            children: [
                              const GradientFader.bottom(),

                              Padding(
                                padding: EdgeInsets.only(
                                  bottom:
                                      MediaQuery.paddingOf(context).bottom + 8,
                                ),
                                child: GlassContainer(
                                  child: StepNavigationRow(
                                    totalSteps: 3,
                                    currentStep: _currentStep,
                                    title: _selectedServiceIds.isNotEmpty
                                        ? 'Выбрано: ${_selectedServiceIds.length}'
                                        : 'Выберите услуги',
                                    subtitle: _selectedServiceIds.isNotEmpty
                                        ? '$selectedDuration мин. • ${AppHelpers.formatCurrency(selectedSum)}'
                                        : 'Шаг 2 из 3',
                                    isForwardEnabled:
                                        _selectedServiceIds.isNotEmpty,
                                    onBackPressed: () {
                                      setState(() {
                                        _selectedClient = null;
                                        _currentStep = 1;
                                      });
                                    },
                                    onForwardPressed: () {
                                      setState(() {
                                        _currentStep = 3;
                                      });
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
            ],
          ),
        );
      },
    );
  }

  // --- STEP 3: DETAILS AND SAVE ---
  Widget _buildStep3AppointmentDetails() {
    final services = ref.watch(servicesProvider);

    return Builder(
      builder: (context) {
        final safePadding = MediaQuery.paddingOf(context);
        final double totalTopPadding = safePadding.top + 16;

        return Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Form(
              key: _formKey,
              child: ListView(
                key: const ValueKey('step3'),
                padding: EdgeInsets.fromLTRB(
                  16,
                  totalTopPadding,
                  16,
                  MediaQuery.paddingOf(context).bottom + 8 + 64 + 16,
                ),
                children: [
                  // Step 1 summary card
                  Card(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.04),
                    child: ListTile(
                      leading: const Icon(Icons.person, color: Colors.grey),
                      title: Text(_selectedClient?.name ?? ''),
                      subtitle: Text(_selectedClient?.phone ?? ''),
                      trailing: const Icon(Icons.edit_outlined, size: 18),
                      onTap: _selectClient,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Step 2 summary card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.spa_outlined,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Выбранные услуги',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 20),
                                onPressed: () {
                                  setState(() {
                                    _currentStep = 2;
                                  });
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Divider(height: 1),
                          const SizedBox(height: 8),
                          ..._selectedServiceIds.map((sId) {
                            final s = services.firstWhere(
                              (element) => element.id == sId,
                              orElse: () => Service(
                                id: '',
                                name: '',
                                durationMinutes: 0,
                                price: 0,
                              ),
                            );
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 6.0,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.check_rounded,
                                    size: 16,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      s.name,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${s.durationMinutes} мин • ${AppHelpers.formatCurrency(s.price)}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  AppointmentDateTimeSelector(
                    selectedDate: _selectedDate,
                    selectedTime: _selectedTime,
                    onSelectDate: _selectDate,
                    onSelectTime: _selectTime,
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
                          _discountValueController.text = _priceController.text;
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
                      totalSteps: 3,
                      currentStep: _currentStep,
                      title: 'Проверьте данные',
                      subtitle: 'Шаг 3 из 3',
                      isForwardEnabled: true,
                      onBackPressed: () {
                        setState(() {
                          _currentStep = 2;
                        });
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
