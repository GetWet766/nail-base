import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:nail_base/shared/widgets/gradient_fader.dart';
import 'package:nail_base/shared/widgets/xr_navigation_bar.dart';

class MainNavigationShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  // Добавляем возможность кастомной настройки цвета подложки, если фон экрана изменится
  final Color? underGradientColor;

  const MainNavigationShell({
    super.key,
    required this.navigationShell,
    this.underGradientColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentIndex = navigationShell.currentIndex;
    final isDark = theme.brightness == Brightness.dark;
    final activeColor = theme.colorScheme.primary;
    final inactiveColor = isDark ? Colors.white54 : Colors.black45;
    final realIndicatorPadding = MediaQuery.viewPaddingOf(context);

    return Scaffold(
      extendBody: true, // Позволяет контенту заезжать под XrNavigationBar
      body: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          padding: realIndicatorPadding,
          viewPadding: realIndicatorPadding,
        ),
        child: navigationShell,
      ),
      bottomNavigationBar: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // 1. Слой градиента-подложки под NavigationBar
          const GradientFader.bottom(),
          // 2. Оригинальный пространственный (XR) навигейшн бар
          XrNavigationBar(
            selectedIndex: currentIndex,
            onDestinationSelected: (index) {
              navigationShell.goBranch(
                index,
                initialLocation: index == currentIndex,
              );
            },
            destinations: MainTapHeader.values.map((tab) {
              return XrNavigationDestination(
                icon: Icon(tab.icon, fill: 0, color: inactiveColor),
                selectedIcon: Icon(tab.icon, fill: 1, color: activeColor),
                label: tab.label,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

enum MainTapHeader {
  dashboard('Аналитика'),
  calendar('Календарь'),
  clients('Клиенты'),
  catalog('Услуги');

  final String label;
  const MainTapHeader(this.label);

  IconData get icon {
    switch (this) {
      case MainTapHeader.dashboard:
        return Symbols.analytics_rounded;
      case MainTapHeader.calendar:
        return Symbols.calendar_month_rounded;
      case MainTapHeader.clients:
        return Symbols.person_raised_hand_rounded;
      case MainTapHeader.catalog:
        return Symbols.attach_money_rounded;
    }
  }
}

class MainTapHeaderHelper {
  static List<MainTapHeader> values() => MainTapHeader.values;
}
