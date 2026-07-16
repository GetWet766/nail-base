import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/helpers.dart';
import '../../../appointments/domain/appointment_status.dart';
import '../../../appointments/presentation/providers/appointments_provider.dart';
import '../../../clients/presentation/providers/clients_provider.dart';
import '../../../clients/domain/client_model.dart';

class PortfolioScreen extends ConsumerStatefulWidget {
  const PortfolioScreen({super.key});

  @override
  ConsumerState<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends ConsumerState<PortfolioScreen> {
  Client? _selectedClientFilter;
  DateTime? _selectedDateFilter;

  @override
  Widget build(BuildContext context) {
    final appointments = ref.watch(appointmentsProvider);
    final clients = ref.watch(clientsProvider);

    // Flatten appointments to photos with their details
    final List<PortfolioItem> portfolioItems = [];
    for (var app in appointments) {
      if (app.status == AppointmentStatus.completed && app.photoPaths.isNotEmpty) {
        final client = clients.firstWhere(
          (c) => c.id == app.clientId,
          orElse: () => Client(id: '', name: 'Удаленный клиент', phone: '', notes: ''),
        );
        for (var path in app.photoPaths) {
          portfolioItems.add(
            PortfolioItem(
              filePath: path,
              clientName: client.name,
              clientId: client.id,
              date: app.dateTime,
              appointmentId: app.id,
            ),
          );
        }
      }
    }

    // Sort newest first
    portfolioItems.sort((a, b) => b.date.compareTo(a.date));

    // Apply filters
    var filteredItems = portfolioItems;
    if (_selectedClientFilter != null) {
      filteredItems = filteredItems.where((item) => item.clientId == _selectedClientFilter!.id).toList();
    }
    if (_selectedDateFilter != null) {
      filteredItems = filteredItems.where((item) {
        return item.date.year == _selectedDateFilter!.year &&
               item.date.month == _selectedDateFilter!.month &&
               item.date.day == _selectedDateFilter!.day;
      }).toList();
    }


    return Scaffold(
      appBar: AppBar(
        title: const Text('Галерея работ'),
        actions: [
          if (_selectedClientFilter != null || _selectedDateFilter != null)
            IconButton(
              icon: const Icon(Icons.filter_alt_off, color: Colors.redAccent),
              onPressed: () {
                setState(() {
                  _selectedClientFilter = null;
                  _selectedDateFilter = null;
                });
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  // Client filter chip
                  ChoiceChip(
                    avatar: const Icon(Icons.person, size: 16),
                    label: Text(_selectedClientFilter?.name ?? 'Фильтр по клиенту'),
                    selected: _selectedClientFilter != null,
                    onSelected: (val) {
                      _showClientFilterPicker(clients);
                    },
                  ),
                  const SizedBox(width: 8),
                  // Date filter chip
                  ChoiceChip(
                    avatar: const Icon(Icons.date_range, size: 16),
                    label: Text(
                      _selectedDateFilter != null
                          ? AppHelpers.formatShortDate(_selectedDateFilter!)
                          : 'Фильтр по дате',
                    ),
                    selected: _selectedDateFilter != null,
                    onSelected: (val) {
                      _pickDateFilter();
                    },
                  ),
                ],
              ),
            ),
          ),
          
          // Image Grid
          Expanded(
            child: filteredItems.isEmpty
                ? const Center(
                    child: Text(
                      'Фото не найдены. Выберите другие фильтры\nили добавьте фото к завершенным записям.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = filteredItems[index];
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: GestureDetector(
                          onTap: () => _viewPhotoDetail(context, item),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(
                                File(item.filePath),
                                fit: BoxFit.cover,
                              ),
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [Colors.black87, Colors.transparent],
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                    ),
                                  ),
                                  child: Text(
                                    item.clientName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showClientFilterPicker(List<Client> clients) {
    showModalBottomSheet<Client>(
      context: context,
      builder: (context) => ListView.builder(
        shrinkWrap: true,
        itemCount: clients.length,
        itemBuilder: (context, idx) {
          final c = clients[idx];
          return ListTile(
            title: Text(c.name),
            onTap: () => Navigator.of(context).pop(c),
          );
        },
      ),
    ).then((client) {
      if (client != null) {
        setState(() {
          _selectedClientFilter = client;
        });
      }
    });
  }

  Future<void> _pickDateFilter() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateFilter ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDateFilter = picked;
      });
    }
  }

  void _viewPhotoDetail(BuildContext context, PortfolioItem item) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Image.file(File(item.filePath)),
                  Container(
                    width: double.infinity,
                    color: Colors.black54,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.clientName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppHelpers.formatDate(item.date),
                          style: const TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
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

class PortfolioItem {
  final String filePath;
  final String clientName;
  final String clientId;
  final DateTime date;
  final String appointmentId;

  PortfolioItem({
    required this.filePath,
    required this.clientName,
    required this.clientId,
    required this.date,
    required this.appointmentId,
  });
}
