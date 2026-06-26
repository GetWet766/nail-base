import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/database_provider.dart';
import '../../domain/service_model.dart';

final servicesProvider = StateNotifierProvider<ServicesNotifier, List<Service>>((ref) {
  final hiveService = ref.watch(hiveServiceProvider);
  return ServicesNotifier(hiveService);
});

class ServicesNotifier extends StateNotifier<List<Service>> {
  final _uuid = const Uuid();
  final _hiveService;

  ServicesNotifier(this._hiveService) : super([]) {
    _loadServices();
  }

  void _loadServices() {
    state = _hiveService.getServices();
  }

  Future<void> addService({
    required String name,
    required int durationMinutes,
    required double price,
  }) async {
    final newService = Service(
      id: _uuid.v4(),
      name: name,
      durationMinutes: durationMinutes,
      price: price,
    );
    await _hiveService.saveService(newService);
    state = [...state, newService];
  }

  Future<void> updateService(Service updated) async {
    await _hiveService.saveService(updated);
    state = [
      for (final service in state)
        if (service.id == updated.id) updated else service
    ];
  }

  Future<void> deleteService(String id) async {
    await _hiveService.deleteService(id);
    state = state.where((element) => element.id != id).toList();
  }
}
