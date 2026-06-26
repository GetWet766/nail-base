import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../updates/presentation/providers/update_provider.dart';
import '../../../updates/presentation/widgets/update_dialog.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _templateController = TextEditingController();
  final _repoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final hive = ref.read(hiveServiceProvider);
      _templateController.text = hive.getMessageTemplate();
      _repoController.text = hive.getGithubRepoUrl();
    });
  }

  @override
  void dispose() {
    _templateController.dispose();
    _repoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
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
                          await ref.read(hiveServiceProvider).saveMessageTemplate(templateText);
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
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Обновление приложения',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Репозиторий GitHub для проверки обновлений (в формате owner/repo):',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _repoController,
                    decoration: const InputDecoration(
                      hintText: 'owner/repo (например, mihail/nail-base)',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final repoText = _repoController.text.trim();
                            if (repoText.isNotEmpty) {
                              await ref.read(hiveServiceProvider).saveGithubRepoUrl(repoText);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Настройки репозитория сохранены!')),
                                );
                              }
                            }
                          },
                          child: const Text('Сохранить репозиторий'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Consumer(
                          builder: (context, ref, child) {
                            final updateState = ref.watch(updateProvider);

                            return ElevatedButton(
                              onPressed: updateState.isLoading
                                  ? null
                                  : () async {
                                      // First save the repo URL if they typed a new one
                                      final repoText = _repoController.text.trim();
                                      if (repoText.isNotEmpty) {
                                        await ref.read(hiveServiceProvider).saveGithubRepoUrl(repoText);
                                      }

                                      await ref.read(updateProvider.notifier).checkForUpdates(silent: false);
                                      final result = ref.read(updateProvider);

                                      result.when(
                                        data: (info) {
                                          if (info == null) return;
                                          if (info.hasUpdate) {
                                            showDialog(
                                              context: context,
                                              builder: (context) => UpdateDialog(updateInfo: info),
                                            );
                                          } else {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'У вас установлена последняя версия (${info.currentVersion})',
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                        loading: () {},
                                        error: (err, stack) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Ошибка проверки: $err')),
                                          );
                                        },
                                      );
                                    },
                              child: updateState.isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Text('Проверить обновления'),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}
