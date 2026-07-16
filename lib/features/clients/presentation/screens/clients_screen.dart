import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m3e_core/m3e_core.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:nail_base/shared/widgets/xr_app_bar.dart';
import 'package:nail_base/shared/widgets/xr_navigation_bar.dart';
import '../../../../core/utils/helpers.dart';
import '../providers/clients_provider.dart';

class ClientsScreen extends ConsumerWidget {
  const ClientsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final clients = ref.watch(filteredClientsProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: XrAppBar(
        title: const Text('Клиентская база'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Поиск по имени или телефону...',
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              suffixIcon: ref.watch(clientSearchQueryProvider).isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.grey),
                      onPressed: () {
                        ref.read(clientSearchQueryProvider.notifier).state = '';
                      },
                    )
                  : null,
            ),
          ),
        ),
      ),
      body: Builder(
        builder: (context) {
          final safePadding = MediaQuery.paddingOf(context);
          final double totalTopPadding = safePadding.top + 16;

          return ListView(
            padding: EdgeInsets.fromLTRB(16, totalTopPadding, 16, 16),
            children: [
              // Padding(
              //   padding: const EdgeInsets.all(16.0),
              //   child: TextField(
              //     onChanged: (val) {
              //       ref.read(clientSearchQueryProvider.notifier).state = val;
              //     },
              //     decoration: InputDecoration(
              //       hintText: 'Поиск по имени или телефону...',
              //       prefixIcon: const Icon(Icons.search, color: Colors.grey),
              //       suffixIcon: ref.watch(clientSearchQueryProvider).isNotEmpty
              //           ? IconButton(
              //               icon: const Icon(Icons.clear, color: Colors.grey),
              //               onPressed: () {
              //                 ref.read(clientSearchQueryProvider.notifier).state =
              //                     '';
              //               },
              //             )
              //           : null,
              //     ),
              //   ),
              // ),
              M3ECardColumn(
                color: theme.colorScheme.surfaceContainer,
                onTap: (index) {
                  final client = clients[index];
                  context.push('/client-detail', extra: client);
                },
                children: clients
                    .map(
                      (client) => Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.primary.withOpacity(0.1),
                            foregroundColor: Theme.of(
                              context,
                            ).colorScheme.primary,
                            child: Text(
                              client.name.isNotEmpty
                                  ? client.name[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  client.name,
                                  overflow: .ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  client.phone,
                                  overflow: .ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  'Визитов: ${client.totalVisits} • Потрачено: ${AppHelpers.formatCurrency(client.totalSpent)}',
                                  overflow: .ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Icon(
                            Symbols.chevron_forward_rounded,
                            color: theme.colorScheme.primary,
                          ),
                        ],
                      ),
                    )
                    .toList(),
              ),
              //   clients.isEmpty
              //       ? Center(
              //           child: Text(
              //             ref.read(clientSearchQueryProvider).isEmpty
              //                 ? 'Список клиентов пуст. Добавьте первого!'
              //                 : 'Клиенты не найдены.',
              //             style: const TextStyle(color: Colors.grey),
              //           ),
              //         )
              //       : ListView.builder(
              //           itemCount: clients.length,
              //           padding: const EdgeInsets.fromLTRB(0, 0, 0, 110),
              //           itemBuilder: (context, index) {
              //             final client = clients[index];
              //             return Padding(
              //               padding: const EdgeInsets.symmetric(
              //                 horizontal: 16,
              //                 vertical: 6,
              //               ),
              //               child: Card(
              //                 child: ListTile(
              //                   contentPadding: const EdgeInsets.symmetric(
              //                     horizontal: 20,
              //                     vertical: 10,
              //                   ),
              //                   leading: CircleAvatar(
              //                     backgroundColor: Theme.of(
              //                       context,
              //                     ).colorScheme.primary.withOpacity(0.1),
              //                     foregroundColor: Theme.of(
              //                       context,
              //                     ).colorScheme.primary,
              //                     child: Text(
              //                       client.name.isNotEmpty
              //                           ? client.name[0].toUpperCase()
              //                           : '?',
              //                       style: const TextStyle(
              //                         fontWeight: FontWeight.bold,
              //                       ),
              //                     ),
              //                   ),
              //                   title: Text(
              //                     client.name,
              //                     style: const TextStyle(
              //                       fontWeight: FontWeight.bold,
              //                       fontSize: 16,
              //                     ),
              //                   ),
              //                   subtitle: Column(
              //                     crossAxisAlignment: CrossAxisAlignment.start,
              //                     children: [
              //                       const SizedBox(height: 4),
              //                       Text(
              //                         client.phone,
              //                         style: const TextStyle(fontSize: 13),
              //                       ),
              //                       const SizedBox(height: 2),
              //                       Text(
              //                         'Визитов: ${client.totalVisits} • Потрачено: ${AppHelpers.formatCurrency(client.totalSpent)}',
              //                         style: TextStyle(
              //                           fontSize: 11,
              //                           color: isDark
              //                               ? Colors.white54
              //                               : Colors.black54,
              //                         ),
              //                       ),
              //                     ],
              //                   ),
              //                   trailing: const Icon(
              //                     Icons.arrow_forward_ios,
              //                     size: 16,
              //                     color: Colors.grey,
              //                   ),
              //                   onTap: () {
              //                     context.push('/client-detail', extra: client);
              //                   },
              //                 ),
              //               ),
              //             );
              //           },
              //         ),
            ],
          );
        },
      ),
      floatingActionButtonLocation: const XrFabLocation(),
      floatingActionButton: FloatingActionButton(
        heroTag: 'clients_fab',
        onPressed: () {
          context.push('/client-form');
        },
        child: const Icon(Icons.person_add),
      ),
    );
  }
}
