import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nail_base/shared/widgets/xr_app_bar.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../core/theme/theme_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _templateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final hive = ref.read(hiveServiceProvider);
      _templateController.text = hive.getMessageTemplate();
    });
  }

  @override
  void dispose() {
    _templateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    final safePadding = MediaQuery.paddingOf(context);
    const appBarHeight = kAppBarHeight + 8;
    final double totalTopPadding = safePadding.top + appBarHeight + 16;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const XrAppBar(title: Text('Настройки')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, totalTopPadding, 16, 16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Оформление',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    title: const Text('Темная тема'),
                    value: themeMode == ThemeMode.dark,
                    activeColor: Theme.of(context).colorScheme.primary,
                    onChanged: (val) {
                      ref.read(themeModeProvider.notifier).toggleTheme();
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Шаблон напоминания',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Используйте теги {name}, {date}, {time} для автоподстановки.',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _templateController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText: 'Текст напоминания...',
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final templateText = _templateController.text.trim();
                        if (templateText.isNotEmpty) {
                          await ref
                              .read(hiveServiceProvider)
                              .saveMessageTemplate(templateText);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Шаблон сохранен!')),
                            );
                          }
                        }
                      },
                      child: const Text('Сохранить шаблон'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
