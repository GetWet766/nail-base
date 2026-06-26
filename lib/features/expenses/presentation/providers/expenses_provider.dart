import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/database_provider.dart';
import '../../domain/expense_model.dart';

final expensesProvider = StateNotifierProvider<ExpensesNotifier, List<Expense>>((ref) {
  final hiveService = ref.watch(hiveServiceProvider);
  return ExpensesNotifier(hiveService);
});

class ExpensesNotifier extends StateNotifier<List<Expense>> {
  final _uuid = const Uuid();
  final _hiveService;

  ExpensesNotifier(this._hiveService) : super([]) {
    _loadExpenses();
  }

  void _loadExpenses() {
    state = _hiveService.getExpenses();
  }

  Future<void> addExpense({
    required String name,
    required double amount,
    required DateTime date,
    required String category,
  }) async {
    final newExpense = Expense(
      id: _uuid.v4(),
      name: name,
      amount: amount,
      date: date,
      category: category,
    );
    await _hiveService.saveExpense(newExpense);
    state = [...state, newExpense];
  }

  Future<void> updateExpense(Expense updated) async {
    await _hiveService.saveExpense(updated);
    state = [
      for (final expense in state)
        if (expense.id == updated.id) updated else expense
    ];
  }

  Future<void> deleteExpense(String id) async {
    await _hiveService.deleteExpense(id);
    state = state.where((element) => element.id != id).toList();
  }
}
