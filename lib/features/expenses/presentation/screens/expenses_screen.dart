import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/utils/helpers.dart';
import '../../domain/expense_model.dart';
import '../providers/expenses_provider.dart';

class ExpensesScreen extends ConsumerStatefulWidget {
  const ExpensesScreen({super.key});

  @override
  ConsumerState<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends ConsumerState<ExpensesScreen> {
  @override
  Widget build(BuildContext context) {
    final expenses = ref.watch(expensesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Sort expenses newest first
    final sortedExpenses = List<Expense>.from(expenses)
      ..sort((a, b) => b.date.compareTo(a.date));

    // Calculate current month's expenses
    final now = DateTime.now();
    final currentMonthExpenses = expenses
        .where((e) {
          return e.date.year == now.year && e.date.month == now.month;
        })
        .fold<double>(0.0, (sum, item) => sum + item.amount);

    return Scaffold(
      appBar: AppBar(title: const Text('Расходы')),
      body: Column(
        children: [
          // Month Summary Banner
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [
                        Theme.of(context).colorScheme.primary.withOpacity(0.15),
                        Theme.of(context).colorScheme.primary.withOpacity(0.05),
                      ]
                    : [
                        Theme.of(context).colorScheme.primary.withOpacity(0.12),
                        Theme.of(context).colorScheme.primary.withOpacity(0.02),
                      ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.12),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Расходы за ${DateFormat('MMMM yyyy', 'ru_RU').format(now)}',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppHelpers.formatCurrency(currentMonthExpenses),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Expenses List
          Expanded(
            child: sortedExpenses.isEmpty
                ? const Center(
                    child: Text(
                      'Список расходов пуст. Добавьте первый!',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: sortedExpenses.length,
                    itemBuilder: (context, index) {
                      final expense = sortedExpenses[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            leading: _buildCategoryIcon(expense.category),
                            title: Text(
                              expense.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  _getCategoryLabel(expense.category),
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  DateFormat('dd.MM.yyyy').format(expense.date),
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                            trailing: Text(
                              AppHelpers.formatCurrency(expense.amount),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Colors.redAccent,
                              ),
                            ),
                            onTap: () => _showExpenseDialog(expense: expense),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'expenses_fab',
        onPressed: () => _showExpenseDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildCategoryIcon(String category) {
    IconData icon;
    Color color;

    switch (category) {
      case 'materials':
        icon = Icons.shopping_bag_outlined;
        color = Colors.purple;
        break;
      case 'rent':
        icon = Icons.home_work_outlined;
        color = Colors.blue;
        break;
      case 'marketing':
        icon = Icons.campaign_outlined;
        color = Colors.orange;
        break;
      default:
        icon = Icons.category_outlined;
        color = Colors.teal;
    }

    return CircleAvatar(
      backgroundColor: color.withOpacity(0.12),
      foregroundColor: color,
      child: Icon(icon),
    );
  }

  String _getCategoryLabel(String category) {
    switch (category) {
      case 'materials':
        return 'Материалы';
      case 'rent':
        return 'Аренда';
      case 'marketing':
        return 'Реклама';
      default:
        return 'Другое';
    }
  }

  void _showExpenseDialog({Expense? expense}) {
    final isEdit = expense != null;
    final nameController = TextEditingController(text: expense?.name ?? '');
    final amountController = TextEditingController(
      text: expense?.amount.toString() ?? '',
    );
    DateTime selectedDate = expense?.date ?? DateTime.now();
    String category = expense?.category ?? 'materials';
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return AlertDialog(
              title: Text(isEdit ? 'Редактировать расход' : 'Новый расход'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Что куплено / Описание *',
                        ),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Заполните описание'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: amountController,
                        decoration: const InputDecoration(
                          labelText: 'Сумма (₽) *',
                        ),
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Укажите сумму';
                          final val = double.tryParse(v);
                          if (val == null || val <= 0)
                            return 'Некорректная сумма';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      // Date Picker field
                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: dialogCtx,
                            initialDate: selectedDate,
                            firstDate: DateTime.now().subtract(
                              const Duration(days: 365),
                            ),
                            lastDate: DateTime.now().add(
                              const Duration(days: 365),
                            ),
                          );
                          if (picked != null) {
                            setDialogState(() {
                              selectedDate = picked;
                            });
                          }
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Дата расхода',
                            prefixIcon: Icon(Icons.calendar_today),
                          ),
                          child: Text(
                            DateFormat('dd.MM.yyyy').format(selectedDate),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Категория:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: category,
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'materials',
                            child: Text('Материалы'),
                          ),
                          DropdownMenuItem(
                            value: 'rent',
                            child: Text('Аренда'),
                          ),
                          DropdownMenuItem(
                            value: 'marketing',
                            child: Text('Реклама'),
                          ),
                          DropdownMenuItem(
                            value: 'other',
                            child: Text('Другое'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() {
                              category = val;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                if (isEdit)
                  TextButton(
                    onPressed: () {
                      ref
                          .read(expensesProvider.notifier)
                          .deleteExpense(expense.id);
                      Navigator.of(dialogCtx).pop();
                    },
                    child: const Text(
                      'Удалить',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: const Text('Отмена'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      final name = nameController.text.trim();
                      final amount = double.parse(amountController.text);

                      if (isEdit) {
                        ref
                            .read(expensesProvider.notifier)
                            .updateExpense(
                              expense.copyWith(
                                name: name,
                                amount: amount,
                                date: selectedDate,
                                category: category,
                              ),
                            );
                      } else {
                        ref
                            .read(expensesProvider.notifier)
                            .addExpense(
                              name: name,
                              amount: amount,
                              date: selectedDate,
                              category: category,
                            );
                      }
                      Navigator.of(dialogCtx).pop();
                    }
                  },
                  child: const Text('Сохранить'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
