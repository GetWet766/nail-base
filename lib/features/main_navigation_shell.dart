import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainNavigationShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainNavigationShell({
    super.key,
    required this.navigationShell,
  });

  @override
  Widget build(BuildContext context) {
    final currentIndex = navigationShell.currentIndex;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = Theme.of(context).colorScheme.primary;
    final inactiveColor = isDark ? Colors.white54 : Colors.black45;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1A24).withOpacity(0.9) : Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(
            color: activeColor.withOpacity(0.12),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black.withOpacity(0.4) : Colors.grey.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: MainTapHeader.values.map((tab) {
            final isSelected = currentIndex == tab.index;
            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  navigationShell.goBranch(
                    tab.index,
                    initialLocation: tab.index == currentIndex,
                  );
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? activeColor.withOpacity(0.15) : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        tab.getIcon(isSelected),
                        color: isSelected ? activeColor : inactiveColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tab.label,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? activeColor : inactiveColor,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

enum MainTapHeader {
  dashboard('Аналитика'),
  calendar('Календарь'),
  clients('Клиенты'),
  catalog('Каталог'),
  settings('Настройки');

  final String label;
  const MainTapHeader(this.label);

  IconData getIcon(bool isSelected) {
    switch (this) {
      case MainTapHeader.dashboard:
        return isSelected ? Icons.analytics : Icons.analytics_outlined;
      case MainTapHeader.calendar:
        return isSelected ? Icons.calendar_month : Icons.calendar_month_outlined;
      case MainTapHeader.clients:
        return isSelected ? Icons.people : Icons.people_outline;
      case MainTapHeader.catalog:
        return isSelected ? Icons.spa : Icons.spa_outlined;
      case MainTapHeader.settings:
        return isSelected ? Icons.settings : Icons.settings_outlined;
    }
  }
}

class MainTapHeaderHelper {
  static List<MainTapHeader> values() => MainTapHeader.values;
}
