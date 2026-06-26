import 'package:flutter/material.dart';
import '../../../../core/utils/helpers.dart';
import '../../presentation/providers/dashboard_provider.dart';

class DashboardStatsBoard extends StatelessWidget {
  final DashboardStats stats;
  final String period; // 'today', 'week', 'month'

  const DashboardStatsBoard({
    super.key,
    required this.stats,
    required this.period,
  });

  @override
  Widget build(BuildContext context) {
    double income = 0;
    double expense = 0;
    int procedures = 0;

    switch (period) {
      case 'today':
        income = stats.incomeToday;
        expense = stats.expensesToday;
        procedures = stats.proceduresToday;
        break;
      case 'week':
        income = stats.incomeWeek;
        expense = stats.expensesWeek;
        procedures = stats.proceduresWeek;
        break;
      default:
        income = stats.incomeMonth;
        expense = stats.expensesMonth;
        procedures = stats.proceduresMonth;
    }

    final netProfit = income - expense;
    final primary = Theme.of(context).colorScheme.primary;
    final secondary = Theme.of(context).colorScheme.secondary;

    return Column(
      children: [
        // Main net profit card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [primary, primary.withOpacity(0.8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: primary.withOpacity(0.2),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Чистая прибыль',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppHelpers.formatCurrency(netProfit),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Сеансов: $procedures',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 13,
                    ),
                  ),
                  if (netProfit < 0)
                    const Icon(Icons.trending_down, color: Colors.white)
                  else
                    const Icon(Icons.trending_up, color: Colors.white),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Income & Expense row cards
        Row(
          children: [
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.arrow_upward,
                            size: 16,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'Доходы',
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppHelpers.formatCurrency(income),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.arrow_downward, size: 16, color: secondary),
                          const SizedBox(width: 4),
                          const Text(
                            'Расходы',
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppHelpers.formatCurrency(expense),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
