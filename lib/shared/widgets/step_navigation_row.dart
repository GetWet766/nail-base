import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

class StepNavigationRow extends StatelessWidget {
  final VoidCallback? onBackPressed;
  final VoidCallback? onForwardPressed;
  final String title;
  final String? subtitle;
  final bool isForwardEnabled;
  final int? totalSteps;
  final int? currentStep;

  const StepNavigationRow({
    super.key,
    this.onBackPressed,
    this.onForwardPressed,
    required this.title,
    this.subtitle,
    required this.isForwardEnabled,
    required this.totalSteps,
    required this.currentStep,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        // Левая кнопка (Назад)
        if (totalSteps != null && totalSteps! > 1)
          IconButton(
            style: IconButton.styleFrom(
              backgroundColor: theme.colorScheme.surface.withValues(alpha: 0.5),
              foregroundColor: theme.colorScheme.onSecondaryContainer,
              minimumSize: const Size(48, 48),
            ),
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: onBackPressed,
          ),
        const SizedBox(width: 12),

        // Центральный блок с текстом
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style:
                    (subtitle != null
                            ? theme.textTheme.labelMedium
                            : theme.textTheme.titleMedium)
                        ?.copyWith(
                          color: theme.colorScheme.onSecondaryContainer
                              .withValues(alpha: subtitle != null ? 0.7 : 1),
                          fontWeight: FontWeight.bold,
                        ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),

        // Правая кнопка (Вперёд)
        IconButton(
          style: IconButton.styleFrom(
            backgroundColor: isForwardEnabled
                ? theme.colorScheme.primary
                : theme.colorScheme.surface.withValues(alpha: 0.2),
            foregroundColor: isForwardEnabled
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSecondaryContainer.withValues(alpha: 0.3),
            minimumSize: const Size(48, 48),
          ),
          icon: Icon(
            currentStep == totalSteps
                ? Symbols.save_rounded
                : Symbols.arrow_forward_rounded,
          ),
          onPressed: isForwardEnabled ? onForwardPressed : null,
        ),
      ],
    );
  }
}
