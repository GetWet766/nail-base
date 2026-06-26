import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../clients/domain/client_model.dart';
import '../../../clients/presentation/providers/clients_provider.dart';

class ClientSearchSheet extends ConsumerStatefulWidget {
  final List<Client> clients;
  const ClientSearchSheet({super.key, required this.clients});

  @override
  ConsumerState<ClientSearchSheet> createState() => _ClientSearchSheetState();
}

class _ClientSearchSheetState extends ConsumerState<ClientSearchSheet> {
  late List<Client> _filtered;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filtered = widget.clients;
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filtered = widget.clients.where((c) {
        return c.name.toLowerCase().contains(query) || c.phone.contains(query);
      }).toList();
    });
  }

  void _showQuickAddClientDialog(BuildContext context) {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: const Text('Быстрое добавление клиента'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'ФИО *'),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Введите имя' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'Телефон *'),
                  keyboardType: TextInputType.phone,
                  validator: (v) => v == null || v.trim().isEmpty ? 'Введите телефон' : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  final name = nameController.text.trim();
                  final phone = phoneController.text.trim();

                  final newClient = await ref.read(clientsProvider.notifier).addClient(
                        name: name,
                        phone: phone,
                        notes: '',
                      );

                  if (dialogCtx.mounted) {
                    Navigator.of(dialogCtx).pop(newClient);
                  }
                }
              },
              child: const Text('Создать'),
            ),
          ],
        );
      },
    ).then((client) {
      if (client != null && client is Client) {
        Navigator.of(context).pop(client);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: 20,
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Выбрать клиента',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              hintText: 'Поиск по имени...',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Добавить нового клиента'),
              onPressed: () => _showQuickAddClientDialog(context),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 250,
            child: _filtered.isEmpty
                ? const Center(child: Text('Клиенты не найдены'))
                : ListView.builder(
                    itemCount: _filtered.length,
                    itemBuilder: (context, idx) {
                      final client = _filtered[idx];
                      return ListTile(
                        title: Text(client.name),
                        subtitle: Text(client.phone),
                        onTap: () => Navigator.of(context).pop(client),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
