import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/database_provider.dart';
import '../../domain/client_model.dart';

final clientsProvider = StateNotifierProvider<ClientsNotifier, List<Client>>((ref) {
  final hiveService = ref.watch(hiveServiceProvider);
  return ClientsNotifier(hiveService);
});

class ClientsNotifier extends StateNotifier<List<Client>> {
  final _uuid = const Uuid();
  final _hiveService;

  ClientsNotifier(this._hiveService) : super([]) {
    _loadClients();
  }

  void _loadClients() {
    state = _hiveService.getClients();
  }

  Future<Client> addClient({
    required String name,
    required String phone,
    String? birthday,
    required String notes,
  }) async {
    final newClient = Client(
      id: _uuid.v4(),
      name: name,
      phone: phone,
      birthday: birthday,
      notes: notes,
      totalSpent: 0.0,
      totalVisits: 0,
    );
    await _hiveService.saveClient(newClient);
    state = [...state, newClient];
    return newClient;
  }

  Future<void> updateClient(Client updated) async {
    await _hiveService.saveClient(updated);
    state = [
      for (final client in state)
        if (client.id == updated.id) updated else client
    ];
  }

  Future<void> updateClientStats(String id, double deltaSpent, int deltaVisits) async {
    final clientIndex = state.indexWhere((c) => c.id == id);
    if (clientIndex == -1) return;
    
    final client = state[clientIndex];
    final updated = client.copyWith(
      totalSpent: (client.totalSpent + deltaSpent).clamp(0.0, double.infinity),
      totalVisits: (client.totalVisits + deltaVisits).clamp(0, 1000000),
    );
    await _hiveService.saveClient(updated);
    state = [
      for (final c in state)
        if (c.id == id) updated else c
    ];
  }

  Future<void> deleteClient(String id) async {
    await _hiveService.deleteClient(id);
    state = state.where((element) => element.id != id).toList();
  }
}

// Client filtering / search Providers
final clientSearchQueryProvider = StateProvider<String>((ref) => '');

final filteredClientsProvider = Provider<List<Client>>((ref) {
  final clients = ref.watch(clientsProvider);
  final query = ref.watch(clientSearchQueryProvider).trim().toLowerCase();
  
  // Sort alphabetically
  final sorted = List<Client>.from(clients)..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  
  if (query.isEmpty) {
    return sorted;
  }
  return sorted.where((c) {
    return c.name.toLowerCase().contains(query) || c.phone.contains(query);
  }).toList();
});
