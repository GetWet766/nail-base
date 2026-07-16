import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class XrNavigationBar extends StatelessWidget {
  const XrNavigationBar({
    super.key,
    this.animationDuration,
    this.selectedIndex = 0,
    required this.destinations,
    this.onDestinationSelected,
    this.backgroundColor,
    this.elevation,
    this.shadowColor,
    this.surfaceTintColor,
    this.indicatorColor,
    this.indicatorShape,
    this.height = kNavigationBarHeight, // Строго 80 по гайдлайну
    this.labelBehavior,
    this.overlayColor,
    this.labelTextStyle,
    this.labelPadding,
    this.maintainBottomViewPadding = false,
  }) : assert(destinations.length >= 2),
       assert(0 <= selectedIndex && selectedIndex < destinations.length);

  final Duration? animationDuration;
  final int selectedIndex;
  final List<Widget> destinations;
  final ValueChanged<int>? onDestinationSelected;
  final Color? backgroundColor;
  final double? elevation;
  final Color? shadowColor;
  final Color? surfaceTintColor;
  final Color? indicatorColor;
  final ShapeBorder? indicatorShape;
  final double height;
  final NavigationDestinationLabelBehavior? labelBehavior;
  final WidgetStateProperty<Color?>? overlayColor;
  final WidgetStateProperty<TextStyle?>? labelTextStyle;
  final EdgeInsetsGeometry? labelPadding;
  final bool maintainBottomViewPadding;

  VoidCallback _handleTap(int index) {
    return onDestinationSelected != null
        ? () => onDestinationSelected!(index)
        : () {};
  }

  @override
  Widget build(BuildContext context) {
    final NavigationBarThemeData defaults = _defaultsFor(context);
    final NavigationBarThemeData navigationBarTheme = NavigationBarTheme.of(
      context,
    );

    final NavigationDestinationLabelBehavior effectiveLabelBehavior =
        labelBehavior ??
        navigationBarTheme.labelBehavior ??
        defaults.labelBehavior!;

    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final double effectiveBottomPadding = bottomPadding > 0
        ? bottomPadding + 8.0
        : 16.0;

    // Рассчитываем максимальную ширину капсулы по вашей сетке:
    // Кол-во элементов * 112px + 8px отступа с каждого края (всего 16px)
    final double maxBarWidth = (destinations.length * 112.0) + 16.0;

    return Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1.0,
      child: Padding(
        padding: EdgeInsets.only(
          left: 16.0,
          right: 16.0,
          bottom: effectiveBottomPadding,
        ),
        child: ConstrainedBox(
          // Ограничиваем максимальную ширину, чтобы на планшетах/больших экранах
          // панель сохраняла фиксированный XR-вид, а на узких экранах сжималась.
          constraints: BoxConstraints(maxWidth: maxBarWidth),
          child: Container(
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              shadows: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipPath(
              clipper: const ShapeBorderClipper(shape: StadiumBorder()),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Material(
                  color:
                      (backgroundColor ??
                              navigationBarTheme.backgroundColor ??
                              defaults.backgroundColor!)
                          .withValues(alpha: 0.6),
                  elevation: 0,
                  surfaceTintColor: Colors.transparent,
                  shape: StadiumBorder(
                    side: BorderSide(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.08),
                      width: 1.2,
                    ),
                  ),
                  child: Semantics(
                    role: SemanticsRole.tabBar,
                    explicitChildNodes: true,
                    container: true,
                    child: SizedBox(
                      height: height, // Ровно 80.0
                      child: Padding(
                        // Отступ 8px слева и справа до первого и последнего элемента
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Row(
                          children: <Widget>[
                            for (int i = 0; i < destinations.length; i++)
                              Expanded(
                                child: MergeSemantics(
                                  child: Semantics(
                                    role: SemanticsRole.tab,
                                    selected: i == selectedIndex,
                                    child: _SelectableAnimatedBuilder(
                                      duration:
                                          animationDuration ??
                                          const Duration(milliseconds: 500),
                                      isSelected: i == selectedIndex,
                                      builder:
                                          (
                                            BuildContext context,
                                            Animation<double> animation,
                                          ) {
                                            return _NavigationDestinationInfo(
                                              index: i,
                                              selectedIndex: selectedIndex,
                                              totalNumberOfDestinations:
                                                  destinations.length,
                                              selectedAnimation: animation,
                                              labelBehavior:
                                                  effectiveLabelBehavior,
                                              indicatorColor: indicatorColor,
                                              indicatorShape: indicatorShape,
                                              overlayColor: overlayColor,
                                              onTap: _handleTap(i),
                                              labelTextStyle: labelTextStyle,
                                              labelPadding: labelPadding,
                                              child: destinations[i],
                                            );
                                          },
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class XrNavigationDestination extends StatelessWidget {
  const XrNavigationDestination({
    super.key,
    required this.icon,
    this.selectedIcon,
    required this.label,
    this.tooltip,
    this.enabled = true,
  });

  final Widget icon;
  final Widget? selectedIcon;
  final String label;
  final String? tooltip;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final _NavigationDestinationInfo info = _NavigationDestinationInfo.of(
      context,
    );
    const selectedState = <WidgetState>{WidgetState.selected};
    const unselectedState = <WidgetState>{};
    const disabledState = <WidgetState>{WidgetState.disabled};

    final NavigationBarThemeData navigationBarTheme = NavigationBarTheme.of(
      context,
    );
    final NavigationBarThemeData defaults = _defaultsFor(context);
    final Animation<double> animation = info.selectedAnimation;

    return _NavigationDestinationBuilder(
      label: label,
      tooltip: tooltip,
      enabled: enabled,
      buildIcon: (BuildContext context) {
        final IconThemeData selectedIconTheme =
            navigationBarTheme.iconTheme?.resolve(selectedState) ??
            defaults.iconTheme!.resolve(selectedState)!;
        final IconThemeData unselectedIconTheme =
            navigationBarTheme.iconTheme?.resolve(unselectedState) ??
            defaults.iconTheme!.resolve(unselectedState)!;
        final IconThemeData disabledIconTheme =
            navigationBarTheme.iconTheme?.resolve(disabledState) ??
            defaults.iconTheme!.resolve(disabledState)!;

        final Widget selectedIconWidget = IconTheme.merge(
          data: enabled ? selectedIconTheme : disabledIconTheme,
          child: selectedIcon ?? icon,
        );
        final Widget unselectedIconWidget = IconTheme.merge(
          data: enabled ? unselectedIconTheme : disabledIconTheme,
          child: icon,
        );

        return Stack(
          alignment: Alignment.center,
          children: <Widget>[
            _XrNavigationIndicator(
              animation: animation,
              color:
                  info.indicatorColor ??
                  navigationBarTheme.indicatorColor ??
                  defaults.indicatorColor!,
              shape:
                  info.indicatorShape ??
                  navigationBarTheme.indicatorShape ??
                  defaults.indicatorShape!,
            ),
            _StatusTransitionWidgetBuilder(
              animation: animation,
              builder: (BuildContext context, Widget? child) {
                return animation.isForwardOrCompleted
                    ? selectedIconWidget
                    : unselectedIconWidget;
              },
            ),
          ],
        );
      },
      buildLabel: (BuildContext context) {
        final TextStyle? effectiveSelectedLabelTextStyle =
            info.labelTextStyle?.resolve(selectedState) ??
            navigationBarTheme.labelTextStyle?.resolve(selectedState) ??
            defaults.labelTextStyle!.resolve(selectedState);
        final TextStyle? effectiveUnselectedLabelTextStyle =
            info.labelTextStyle?.resolve(unselectedState) ??
            navigationBarTheme.labelTextStyle?.resolve(unselectedState) ??
            defaults.labelTextStyle!.resolve(unselectedState);
        final TextStyle? effectiveDisabledLabelTextStyle =
            info.labelTextStyle?.resolve(disabledState) ??
            navigationBarTheme.labelTextStyle?.resolve(disabledState) ??
            defaults.labelTextStyle!.resolve(disabledState);

        final EdgeInsetsGeometry labelPadding =
            info.labelPadding ??
            navigationBarTheme.labelPadding ??
            defaults.labelPadding!;

        final textStyle = enabled
            ? animation.isForwardOrCompleted
                  ? effectiveSelectedLabelTextStyle
                  : effectiveUnselectedLabelTextStyle
            : effectiveDisabledLabelTextStyle;

        return Padding(
          padding: labelPadding,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Text(label, style: textStyle),
          ),
        );
      },
    );
  }
}

// ============================================================================
// МОДИФИЦИРОВАННЫЙ ДЕЛЕГАТ РАЗМЕТКИ (ПОДДЕРЖКА ВЕРТИКАЛЬНОЙ СЕТКИ 12 - 32 - 4 - 16 - 16)
// ============================================================================

class _NavigationDestinationLayoutDelegate extends MultiChildLayoutDelegate {
  _NavigationDestinationLayoutDelegate({required this.animation})
    : super(relayout: animation);

  final Animation<double> animation;
  static const int iconId = 1;
  static const int labelId = 2;

  @override
  void performLayout(Size size) {
    // Входной size — это размер таргет-бокса (ширина до 112, высота строго 80)
    final Size iconSize = layoutChild(iconId, BoxConstraints.loose(size));
    final Size labelSize = layoutChild(labelId, BoxConstraints.loose(size));

    // Рассчитываем Y-координату для иконки/индикатора:
    // По спецификации: отступ сверху равен 12dp.
    const double selectedIconY = 12.0;

    // Если используется поведение "только выбранный текст", неактивная иконка центрируется.
    final double unselectedIconY = (size.height - iconSize.height) / 2.0;

    final double iconYPosition = Tween<double>(
      begin: unselectedIconY,
      end: selectedIconY,
    ).transform(animation.value);

    // Центрируем иконку горизонтально внутри элемента
    positionChild(
      iconId,
      Offset((size.width - iconSize.width) / 2.0, iconYPosition),
    );

    // Рассчитываем Y-координату для текста:
    // По спецификации: Точка начала иконки (12.0) + Высота индикатора (32.0) + Пробел (4.0) = 48.0.
    // При высоте текста ~16dp, снизу останется ровно 16dp свободного пространства (80 - 48 - 16 = 16).
    positionChild(
      labelId,
      Offset(
        (size.width - labelSize.width) / 2.0,
        iconYPosition + 32.0 + 4.0, // Высота индикатора 32.0 + отступ 4.0
      ),
    );
  }

  @override
  bool shouldRelayout(_NavigationDestinationLayoutDelegate oldDelegate) {
    return oldDelegate.animation != animation;
  }
}

// ==========================================
// КЛАССЫ FLUTTER (ДЛЯ АВТОНОМНОЙ РАБОТЫ)
// ==========================================

class _NavigationDestinationBuilder extends StatefulWidget {
  const _NavigationDestinationBuilder({
    required this.buildIcon,
    required this.buildLabel,
    required this.label,
    this.tooltip,
    this.enabled = true,
  });

  final WidgetBuilder buildIcon;
  final WidgetBuilder buildLabel;
  final String label;
  final String? tooltip;
  final bool enabled;

  @override
  State<_NavigationDestinationBuilder> createState() =>
      _NavigationDestinationBuilderState();
}

class _NavigationDestinationBuilderState
    extends State<_NavigationDestinationBuilder> {
  final GlobalKey iconKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final _NavigationDestinationInfo info = _NavigationDestinationInfo.of(
      context,
    );
    final NavigationBarThemeData navigationBarTheme = NavigationBarTheme.of(
      context,
    );
    final NavigationBarThemeData defaults = _defaultsFor(context);

    return _NavigationBarDestinationSemantics(
      enabled: widget.enabled,
      child: _NavigationBarDestinationTooltip(
        message: widget.tooltip ?? widget.label,
        child: _IndicatorInkWell(
          iconKey: iconKey,
          labelBehavior: info.labelBehavior,
          customBorder:
              info.indicatorShape ??
              navigationBarTheme.indicatorShape ??
              defaults.indicatorShape,
          overlayColor: info.overlayColor ?? navigationBarTheme.overlayColor,
          onTap: widget.enabled ? info.onTap : null,
          child: Row(
            children: <Widget>[
              Expanded(
                child: _NavigationBarDestinationLayout(
                  icon: widget.buildIcon(context),
                  iconKey: iconKey,
                  label: widget.buildLabel(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IndicatorInkWell extends InkResponse {
  const _IndicatorInkWell({
    required this.iconKey,
    required this.labelBehavior,
    super.overlayColor,
    super.customBorder,
    super.onTap,
    super.child,
  }) : super(containedInkWell: true, highlightColor: Colors.transparent);

  final GlobalKey iconKey;
  final NavigationDestinationLabelBehavior labelBehavior;

  @override
  RectCallback? getRectCallback(RenderBox referenceBox) {
    return () {
      final iconBox = iconKey.currentContext!.findRenderObject()! as RenderBox;
      final Rect iconRect = iconBox.localToGlobal(Offset.zero) & iconBox.size;
      return referenceBox.globalToLocal(iconRect.topLeft) & iconBox.size;
    };
  }
}

class _NavigationDestinationInfo extends InheritedWidget {
  const _NavigationDestinationInfo({
    required this.index,
    required this.selectedIndex,
    required this.totalNumberOfDestinations,
    required this.selectedAnimation,
    required this.labelBehavior,
    required this.indicatorColor,
    required this.indicatorShape,
    required this.overlayColor,
    required this.onTap,
    this.labelTextStyle,
    this.labelPadding,
    required super.child,
  });

  final int index;
  final int selectedIndex;
  final int totalNumberOfDestinations;
  final Animation<double> selectedAnimation;
  final NavigationDestinationLabelBehavior labelBehavior;
  final Color? indicatorColor;
  final ShapeBorder? indicatorShape;
  final WidgetStateProperty<Color?>? overlayColor;
  final VoidCallback onTap;
  final WidgetStateProperty<TextStyle?>? labelTextStyle;
  final EdgeInsetsGeometry? labelPadding;

  static _NavigationDestinationInfo of(BuildContext context) {
    final _NavigationDestinationInfo? result = context
        .dependOnInheritedWidgetOfExactType<_NavigationDestinationInfo>();
    assert(result != null);
    return result!;
  }

  @override
  bool updateShouldNotify(_NavigationDestinationInfo oldWidget) {
    return index != oldWidget.index ||
        totalNumberOfDestinations != oldWidget.totalNumberOfDestinations ||
        selectedAnimation != oldWidget.selectedAnimation ||
        labelBehavior != oldWidget.labelBehavior ||
        onTap != oldWidget.onTap;
  }
}

class _XrNavigationIndicator extends StatelessWidget {
  const _XrNavigationIndicator({
    required this.animation,
    this.color,
    this.width = 64, // Ровно 64 по гайдлайну
    this.height = 32, // Ровно 32 по гайдлайну
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.shape,
  });

  final Animation<double> animation;
  final Color? color;
  final double width;
  final double height;
  final BorderRadius borderRadius;
  final ShapeBorder? shape;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (BuildContext context, Widget? child) {
        final double scale = animation.isDismissed
            ? 0.0
            : Tween<double>(begin: .4, end: 1.0).transform(
                CurveTween(
                  curve: Curves.easeInOutCubicEmphasized,
                ).transform(animation.value),
              );

        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.diagonal3Values(scale, 1.0, 1.0),
          child: child,
        );
      },
      child: _StatusTransitionWidgetBuilder(
        animation: animation,
        builder: (BuildContext context, Widget? child) {
          return _SelectableAnimatedBuilder(
            isSelected: animation.isForwardOrCompleted,
            duration: const Duration(milliseconds: 100),
            alwaysDoFullAnimation: true,
            builder: (BuildContext context, Animation<double> fadeAnimation) {
              return FadeTransition(
                opacity: fadeAnimation,
                child: Ink(
                  width: width,
                  height: height,
                  decoration: ShapeDecoration(
                    shape:
                        shape ??
                        RoundedRectangleBorder(borderRadius: borderRadius),
                    color: color ?? Theme.of(context).colorScheme.secondary,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _NavigationBarDestinationLayout extends StatelessWidget {
  const _NavigationBarDestinationLayout({
    required this.icon,
    required this.iconKey,
    required this.label,
  });

  final Widget icon;
  final GlobalKey iconKey;
  final Widget label;

  @override
  Widget build(BuildContext context) {
    return _DestinationLayoutAnimationBuilder(
      builder: (BuildContext context, Animation<double> animation) {
        return CustomMultiChildLayout(
          delegate: _NavigationDestinationLayoutDelegate(animation: animation),
          children: <Widget>[
            LayoutId(
              id: _NavigationDestinationLayoutDelegate.iconId,
              child: KeyedSubtree(key: iconKey, child: icon),
            ),
            LayoutId(
              id: _NavigationDestinationLayoutDelegate.labelId,
              child: FadeTransition(
                alwaysIncludeSemantics: true,
                opacity: animation,
                child: label,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DestinationLayoutAnimationBuilder extends StatelessWidget {
  const _DestinationLayoutAnimationBuilder({required this.builder});

  final Widget Function(BuildContext, Animation<double>) builder;

  @override
  Widget build(BuildContext context) {
    final _NavigationDestinationInfo info = _NavigationDestinationInfo.of(
      context,
    );
    switch (info.labelBehavior) {
      case NavigationDestinationLabelBehavior.alwaysShow:
        return builder(context, kAlwaysCompleteAnimation);
      case NavigationDestinationLabelBehavior.alwaysHide:
        return builder(context, kAlwaysDismissedAnimation);
      case NavigationDestinationLabelBehavior.onlyShowSelected:
        return _CurvedAnimationBuilder(
          animation: info.selectedAnimation,
          curve: Curves.easeInOutCubicEmphasized,
          reverseCurve: Curves.easeInOutCubicEmphasized.flipped,
          builder: builder,
        );
    }
  }
}

class _NavigationBarDestinationSemantics extends StatelessWidget {
  const _NavigationBarDestinationSemantics({
    required this.enabled,
    required this.child,
  });

  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );
    final _NavigationDestinationInfo destinationInfo =
        _NavigationDestinationInfo.of(context);
    return _StatusTransitionWidgetBuilder(
      animation: destinationInfo.selectedAnimation,
      builder: (BuildContext context, Widget? child) {
        return Semantics(enabled: enabled, button: true, child: child);
      },
      child: kIsWeb
          ? child
          : Stack(
              alignment: Alignment.center,
              children: <Widget>[
                child,
                Semantics(
                  label: localizations.tabLabel(
                    tabIndex: destinationInfo.index + 1,
                    tabCount: destinationInfo.totalNumberOfDestinations,
                  ),
                ),
              ],
            ),
    );
  }
}

class _NavigationBarDestinationTooltip extends StatelessWidget {
  const _NavigationBarDestinationTooltip({
    required this.message,
    required this.child,
  });

  final String message;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: message,
      verticalOffset: 42,
      excludeFromSemantics: true,
      preferBelow: false,
      child: child,
    );
  }
}

class _StatusTransitionWidgetBuilder extends StatusTransitionWidget {
  const _StatusTransitionWidgetBuilder({
    required super.animation,
    required this.builder,
    this.child,
  });

  final TransitionBuilder builder;
  final Widget? child;

  @override
  Widget build(BuildContext context) => builder(context, child);
}

class _SelectableAnimatedBuilder extends StatefulWidget {
  const _SelectableAnimatedBuilder({
    required this.isSelected,
    this.duration = const Duration(milliseconds: 200),
    this.alwaysDoFullAnimation = false,
    required this.builder,
  });

  final bool isSelected;
  final Duration duration;
  final bool alwaysDoFullAnimation;
  final Widget Function(BuildContext, Animation<double>) builder;

  @override
  _SelectableAnimatedBuilderState createState() =>
      _SelectableAnimatedBuilderState();
}

class _SelectableAnimatedBuilderState extends State<_SelectableAnimatedBuilder>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _controller.duration = widget.duration;
    _controller.value = widget.isSelected ? 1.0 : 0.0;
  }

  @override
  void didUpdateWidget(_SelectableAnimatedBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (oldWidget.isSelected != widget.isSelected) {
      if (widget.isSelected) {
        _controller.forward(from: widget.alwaysDoFullAnimation ? 0 : null);
      } else {
        _controller.reverse(from: widget.alwaysDoFullAnimation ? 1 : null);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, _controller);
  }
}

class _CurvedAnimationBuilder extends StatefulWidget {
  const _CurvedAnimationBuilder({
    required this.animation,
    required this.curve,
    required this.reverseCurve,
    required this.builder,
  });

  final Animation<double> animation;
  final Curve curve;
  final Curve reverseCurve;
  final Widget Function(BuildContext, Animation<double>) builder;

  @override
  _CurvedAnimationBuilderState createState() => _CurvedAnimationBuilderState();
}

class _CurvedAnimationBuilderState extends State<_CurvedAnimationBuilder> {
  late AnimationStatus _animationDirection;
  AnimationStatus? _preservedDirection;

  @override
  void initState() {
    super.initState();
    _animationDirection = widget.animation.status;
    _updateStatus(widget.animation.status);
    widget.animation.addStatusListener(_updateStatus);
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_updateStatus);
    super.dispose();
  }

  void _updateStatus(AnimationStatus status) {
    if (_animationDirection != status) {
      setState(() {
        _animationDirection = status;
      });
    }
    switch (status) {
      case AnimationStatus.forward || AnimationStatus.reverse
          when _preservedDirection != null:
        break;
      case AnimationStatus.forward || AnimationStatus.reverse:
        setState(() {
          _preservedDirection = status;
        });
      case AnimationStatus.completed || AnimationStatus.dismissed:
        setState(() {
          _preservedDirection = null;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final shouldUseForwardCurve =
        (_preservedDirection ?? _animationDirection) != AnimationStatus.reverse;

    final Animation<double> curvedAnimation = CurveTween(
      curve: shouldUseForwardCurve ? widget.curve : widget.reverseCurve,
    ).animate(widget.animation);

    return widget.builder(context, curvedAnimation);
  }
}

NavigationBarThemeData _defaultsFor(BuildContext context) {
  return Theme.of(context).useMaterial3
      ? _NavigationBarDefaultsM3(context)
      : _NavigationBarDefaultsM2(context);
}

class _NavigationBarDefaultsM2 extends NavigationBarThemeData {
  _NavigationBarDefaultsM2(BuildContext context)
    : _theme = Theme.of(context),
      _colors = Theme.of(context).colorScheme,
      super(
        height: kNavigationBarHeight,
        elevation: 0.0,
        indicatorShape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      );

  final ThemeData _theme;
  final ColorScheme _colors;

  @override
  Color? get backgroundColor => ElevationOverlay.colorWithOverlay(
    _colors.surface,
    _colors.onSurface,
    3.0,
  );

  @override
  WidgetStateProperty<IconThemeData?>? get iconTheme {
    return const WidgetStatePropertyAll<IconThemeData>(
      IconThemeData(size: 24, color: Colors.transparent),
    );
  }

  @override
  Color? get indicatorColor => _colors.secondary.withValues(alpha: 0.24);

  @override
  WidgetStateProperty<TextStyle?>? get labelTextStyle =>
      WidgetStatePropertyAll<TextStyle?>(
        _theme.textTheme.labelSmall!.copyWith(color: _colors.onSurface),
      );

  @override
  EdgeInsetsGeometry? get labelPadding => const EdgeInsets.only(top: 4);
}

class _NavigationBarDefaultsM3 extends NavigationBarThemeData {
  _NavigationBarDefaultsM3(this.context)
    : super(
        height: kNavigationBarHeight,
        elevation: 3.0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      );

  final BuildContext context;
  late final ColorScheme _colors = Theme.of(context).colorScheme;
  late final TextTheme _textTheme = Theme.of(context).textTheme;

  @override
  Color? get backgroundColor => _colors.surfaceContainer;

  @override
  Color? get shadowColor => Colors.transparent;

  @override
  Color? get surfaceTintColor => Colors.transparent;

  @override
  WidgetStateProperty<IconThemeData?>? get iconTheme {
    return WidgetStateProperty.resolveWith((Set<WidgetState> states) {
      return IconThemeData(
        size: 24.0,
        color: states.contains(WidgetState.disabled)
            ? _colors.onSurfaceVariant.withValues(alpha: 0.38)
            : states.contains(WidgetState.selected)
            ? _colors.onSecondaryContainer
            : _colors.onSurfaceVariant,
      );
    });
  }

  @override
  Color? get indicatorColor => _colors.secondaryContainer;

  @override
  ShapeBorder? get indicatorShape => const StadiumBorder();

  @override
  WidgetStateProperty<TextStyle?>? get labelTextStyle {
    return WidgetStateProperty.resolveWith((Set<WidgetState> states) {
      final TextStyle style = _textTheme.labelMedium!;
      return style.apply(
        color: states.contains(WidgetState.disabled)
            ? _colors.onSurfaceVariant.withValues(alpha: 0.38)
            : states.contains(WidgetState.selected)
            ? _colors.onSurface
            : _colors.onSurfaceVariant,
      );
    });
  }

  @override
  EdgeInsetsGeometry? get labelPadding => const EdgeInsets.only(top: 4);
}

/// Кастомное расположение FAB для парящего навбара.
/// Сдвигает кнопку вверх, чтобы она парила над стеклянной капсулой.
class XrFabLocation extends FloatingActionButtonLocation {
  const XrFabLocation({
    this.adjustment = 0.0, // Дополнительное смещение для тонкой настройки
  });

  final double adjustment;

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry scaffoldGeometry) {
    final double dx = _getOffsetX(scaffoldGeometry);
    final double dy = _getOffsetY(scaffoldGeometry);
    return Offset(dx, dy);
  }

  // Стандартное вычисление координаты X (выравнивание по правому краю)
  double _getOffsetX(ScaffoldPrelayoutGeometry scaffoldGeometry) {
    final double scaffoldWidth = scaffoldGeometry.scaffoldSize.width;
    final double fabWidth = scaffoldGeometry.floatingActionButtonSize.width;
    return scaffoldWidth -
        fabWidth -
        kFloatingActionButtonMargin -
        scaffoldGeometry.minInsets.right;
  }

  // Адаптированная оригинальная формула вычисления координаты Y
  double _getOffsetY(ScaffoldPrelayoutGeometry scaffoldGeometry) {
    final double keyboardHeight = scaffoldGeometry.minInsets.bottom;
    final double systemBottom = scaffoldGeometry.minViewPadding.bottom;

    // Проверяем, открыта ли клавиатура
    final bool isKeyboardOpen = keyboardHeight > systemBottom;

    // Рассчитываем точную высоту нашей парящей панели XrNavigationBar
    final double effectiveBottomPadding = systemBottom > 0
        ? systemBottom + 8
        : 16;
    final double capsuleHeight = kNavigationBarHeight + effectiveBottomPadding;

    // КОРРЕКЦИЯ БАЗОВОЙ ЛИНИИ:
    // Если клавиатура открыта — панель скрывается, берем оригинальный низ.
    // Если закрыта — поднимаем базовую линию на высоту нашей парящей панели.
    final double adjustedContentBottom = isKeyboardOpen
        ? scaffoldGeometry.contentBottom
        : scaffoldGeometry.contentBottom - capsuleHeight;

    // --- НАЧАЛО ОРИГИНАЛЬНОГО ВЫЧИСЛЕНИЯ ---
    final double bottomContentHeight =
        scaffoldGeometry.scaffoldSize.height - adjustedContentBottom;
    final double bottomSheetHeight = scaffoldGeometry.bottomSheetSize.height;
    final double fabHeight = scaffoldGeometry.floatingActionButtonSize.height;
    final double snackBarHeight = scaffoldGeometry.snackBarSize.height;

    final double safeMargin = math.max(
      kFloatingActionButtonMargin,
      scaffoldGeometry.minViewPadding.bottom -
          bottomContentHeight +
          kFloatingActionButtonMargin,
    );

    double fabY = adjustedContentBottom - fabHeight - safeMargin;

    if (snackBarHeight > 0.0) {
      fabY = math.min(
        fabY,
        adjustedContentBottom -
            snackBarHeight -
            fabHeight -
            kFloatingActionButtonMargin,
      );
    }

    if (bottomSheetHeight > 0.0) {
      fabY = math.min(
        fabY,
        adjustedContentBottom - bottomSheetHeight - fabHeight / 2.0,
      );
    }
    // --- КОНЕЦ ОРИГИНАЛЬНОГО ВЫЧИСЛЕНИЯ ---

    return fabY + adjustment;
  }
}

const double kNavigationBarHeight = 80.0;
const double kFloatingActionButtonSize = 56.0;
