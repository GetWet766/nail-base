import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:nail_base/shared/widgets/gradient_fader.dart';

class XrAppBar extends StatelessWidget implements PreferredSizeWidget {
  // Стандартные параметры нативного AppBar
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final Widget? title;
  final List<Widget>? actions;
  final double? elevation;
  final Color? shadowColor;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final IconThemeData? iconTheme;
  final IconThemeData? actionsIconTheme;
  final TextStyle? titleTextStyle;
  final bool? centerTitle;
  final double? titleSpacing;
  final double? leadingWidth;
  final ShapeBorder? shape;
  final PreferredSizeWidget? bottom;

  // Специальные параметры пространственного (XR) интерфейса
  final BorderRadiusGeometry? borderRadius;
  final double horizontalMargin;
  final double topMargin;
  final double toolbarHeight;

  // Цвет градиента-подложки (по умолчанию берется цвет фона Scaffold)
  final Color? underGradientColor;

  const XrAppBar({
    super.key,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.title,
    this.actions,
    this.elevation,
    this.shadowColor,
    this.backgroundColor,
    this.foregroundColor,
    this.iconTheme,
    this.actionsIconTheme,
    this.titleTextStyle,
    this.centerTitle,
    this.titleSpacing,
    this.leadingWidth,
    this.shape,
    this.bottom,
    // Настройки внешнего вида по умолчанию под макет
    this.borderRadius,
    this.horizontalMargin = 12.0,
    this.topMargin = 8.0,
    this.toolbarHeight = kAppBarHeight,
    this.underGradientColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appBarTheme = AppBarTheme.of(context);

    // 1. Настройка цветов и стилей (каскадирование: локально -> тема -> дефолт)
    final Color effectiveForegroundColor =
        foregroundColor ??
        appBarTheme.foregroundColor ??
        (theme.brightness == Brightness.dark ? Colors.white : Colors.black87);

    final Color baseBgColor =
        backgroundColor ??
        appBarTheme.backgroundColor ??
        theme.colorScheme.surface;

    // Делаем фон слегка прозрачным для эффекта стекла, если он изначально непрозрачен
    final Color effectiveBgColor = baseBgColor.withValues(alpha: 0.6);

    // Цвет для плавного ухода контента в прозрачность
    final Color effectiveGradientColor =
        underGradientColor ?? theme.scaffoldBackgroundColor;

    // 2. Настройка текстовых стилей и иконок
    final TextStyle finalTitleTextStyle =
        titleTextStyle ??
        appBarTheme.titleTextStyle ??
        theme.textTheme.titleLarge?.copyWith(
          color: effectiveForegroundColor,
          fontWeight: FontWeight.w400,
          fontSize: 22,
        ) ??
        TextStyle(color: effectiveForegroundColor, fontSize: 22);

    final IconThemeData effectiveIconTheme =
        (iconTheme ?? appBarTheme.iconTheme ?? theme.iconTheme).copyWith(
          color: effectiveForegroundColor,
        );
    final IconThemeData effectiveActionsIconTheme =
        actionsIconTheme ?? appBarTheme.actionsIconTheme ?? effectiveIconTheme;

    // 4. Определение авто-кнопки
    Widget? leadingWidget = leading;
    if (leadingWidget == null && automaticallyImplyLeading) {
      final ScaffoldState? scaffold = Scaffold.maybeOf(context);
      final ModalRoute<dynamic>? parentRoute = ModalRoute.of(context);

      if (scaffold?.hasDrawer ?? false) {
        leadingWidget = IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => scaffold!.openDrawer(),
          tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
        );
      } else if (parentRoute?.impliesAppBarDismissal ?? false) {
        final bool useCloseButton =
            parentRoute is PageRoute<dynamic> && parentRoute.fullscreenDialog;
        leadingWidget = useCloseButton
            ? const CloseButton()
            : const BackButton();
      }
    }

    // Принудительно настраиваем размер кнопок под спецификацию XR (48x48)
    final ThemeData customTheme = theme.copyWith(
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          maximumSize: const Size(48, 48),
          padding: EdgeInsets.zero,
          iconSize: 24,
          foregroundColor: effectiveForegroundColor,
          overlayColor: effectiveForegroundColor.withOpacity(0.08),
        ),
      ),
    );

    // Сборка структуры иконок по нативным правилам
    if (leadingWidget != null) {
      leadingWidget = IconTheme.merge(
        data: effectiveIconTheme,
        child: SizedBox(
          width: leadingWidth ?? 48.0,
          height: 48.0,
          child: Center(child: leadingWidget),
        ),
      );
    }

    Widget? titleWidget = title;
    if (titleWidget != null) {
      titleWidget = DefaultTextStyle(
        style: finalTitleTextStyle,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        child: titleWidget,
      );
    }

    Widget? actionsWidget;
    if (actions != null && actions!.isNotEmpty) {
      actionsWidget = IconTheme.merge(
        data: effectiveActionsIconTheme,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: actions!,
        ),
      );
    }

    final bool finalCenterTitle =
        centerTitle ?? appBarTheme.centerTitle ?? false;

    return Theme(
      data: customTheme,
      child: Stack(
        children: [
          // 1. Слой градиента под AppBar
          const GradientFader.top(),
          // 2. Слой самого AppBar
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.only(
                left: horizontalMargin,
                right: horizontalMargin,
                top: topMargin,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: toolbarHeight,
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
                          color: effectiveBgColor,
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
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12.0,
                            ),
                            child: NavigationToolbar(
                              leading: leadingWidget,
                              middle: titleWidget,
                              trailing: actionsWidget,
                              centerMiddle: finalCenterTitle,
                              middleSpacing:
                                  titleSpacing ??
                                  appBarTheme.titleSpacing ??
                                  NavigationToolbar.kMiddleSpacing,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (bottom != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      height: bottom!.preferredSize.height,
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
                        clipper: const ShapeBorderClipper(
                          shape: StadiumBorder(),
                        ),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                          child: Material(
                            color: effectiveBgColor,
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
                            child: Center(child: bottom!),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
    toolbarHeight +
        topMargin +
        (bottom != null ? bottom!.preferredSize.height + 8.0 : 0.0),
  );
}

const kAppBarHeight = 72.0;
