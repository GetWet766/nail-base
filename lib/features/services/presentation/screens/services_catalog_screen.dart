import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m3e_core/m3e_core.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:nail_base/shared/widgets/xr_app_bar.dart';
import 'package:nail_base/shared/widgets/xr_navigation_bar.dart';
import '../../../../core/utils/helpers.dart';
import '../providers/services_provider.dart';

class ServicesCatalogScreen extends ConsumerStatefulWidget {
  const ServicesCatalogScreen({super.key});

  @override
  ConsumerState<ServicesCatalogScreen> createState() =>
      _ServicesCatalogScreenState();
}

class _ServicesCatalogScreenState extends ConsumerState<ServicesCatalogScreen> {
  @override
  Widget build(BuildContext context) {
    final services = ref.watch(servicesProvider);
    final theme = Theme.of(context);

    final safePadding = MediaQuery.paddingOf(context);
    const appBarHeight = kAppBarHeight + 8;
    final double totalTopPadding = safePadding.top + appBarHeight + 16;
    const double navigationBarHeight = kNavigationBarHeight + 8;
    final double totalBottomPadding =
        safePadding.bottom +
        navigationBarHeight +
        16 +
        kFloatingActionButtonSize +
        16;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const XrAppBar(title: Text('Каталог услуг')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          totalTopPadding,
          16,
          totalBottomPadding,
        ),
        children: [
          M3ECardColumn(
            color: theme.colorScheme.surfaceContainer,
            outerRadius: 16,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            emptyBuilder: const Center(child: Text('Каталог услуг пуст.')),
            onTap: (index) {
              context.push('/services/edit', extra: services[index]);
            },
            children: services.indexed.map(
              (value) {
                final (index, service) = value;
                return Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            service.name,
                            overflow: .ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: .w500,
                            ),
                          ),
                          Row(
                            children: [
                              Icon(
                                Symbols.access_time_rounded,
                                size: 14,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${service.durationMinutes} мин.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Text(
                      AppHelpers.formatCurrency(service.price),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                );
              },
              // (service) => ListTile(
              //   contentPadding: const EdgeInsets.symmetric(
              //     horizontal: 20,
              //     vertical: 8,
              //   ),
              //   title: Text(
              //     service.name,
              //     style: const TextStyle(
              //       fontWeight: FontWeight.bold,
              //       fontSize: 16,
              //     ),
              //   ),
              //   subtitle: Row(
              //     children: [
              //       const Icon(
              //         Icons.access_time,
              //         size: 14,
              //         color: Colors.grey,
              //       ),
              //       const SizedBox(width: 4),
              //       Text('${service.durationMinutes} мин.'),
              //     ],
              //   ),
              //   trailing: Text(
              //     AppHelpers.formatCurrency(service.price),
              //     style: TextStyle(
              //       color: Theme.of(context).colorScheme.primary,
              //       fontWeight: FontWeight.bold,
              //       fontSize: 16,
              //     ),
              //   ),
              //   onTap: () => context.push('/services/edit', extra: service),
              // ),
            ).toList(),
          ),
          // services.isEmpty
          //     ? const Center(child: Text('Каталог услуг пуст.'))
          //     : M3ECardColumn(
          //         itemCount: services.length,
          //         padding: const EdgeInsets.fromLTRB(0, 0, 0, 110),
          //         itemBuilder: (context, index) {
          //           final service = services[index];
          //           return Padding(
          //             padding: const EdgeInsets.only(bottom: 12),
          //             child: Card(
          //               child: ListTile(
          //                 contentPadding: const EdgeInsets.symmetric(
          //                   horizontal: 20,
          //                   vertical: 8,
          //                 ),
          //                 title: Text(
          //                   service.name,
          //                   style: const TextStyle(
          //                     fontWeight: FontWeight.bold,
          //                     fontSize: 16,
          //                   ),
          //                 ),
          //                 subtitle: Row(
          //                   children: [
          //                     const Icon(
          //                       Icons.access_time,
          //                       size: 14,
          //                       color: Colors.grey,
          //                     ),
          //                     const SizedBox(width: 4),
          //                     Text('${service.durationMinutes} мин.'),
          //                   ],
          //                 ),
          //                 trailing: Text(
          //                   AppHelpers.formatCurrency(service.price),
          //                   style: TextStyle(
          //                     color: Theme.of(context).colorScheme.primary,
          //                     fontWeight: FontWeight.bold,
          //                     fontSize: 16,
          //                   ),
          //                 ),
          //                 onTap: () =>
          //                     context.push('/services/edit', extra: service),
          //               ),
          //             ),
          //           );
          //         },
          //       ),
        ],
      ),
      floatingActionButtonLocation: const XrFabLocation(),
      floatingActionButton: FloatingActionButton(
        heroTag: 'services_catalog_fab',
        onPressed: () => context.push('/services/add'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
