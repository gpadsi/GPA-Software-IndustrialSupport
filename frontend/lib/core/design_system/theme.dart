import 'package:flutter/material.dart';

import 'colors.dart';
import 'motion.dart';
import 'shape.dart';
import 'spacing.dart';
import 'typography.dart';
import '../widgets/app_field.dart';
import '../widgets/app_focus_outline.dart';

/// El tema de la app: el mismo de Capital Humano en su apariencia Claro. Cada
/// valor por defecto de Material que pinta algo se reemplaza aquí para que no
/// se cuele ningún color ajeno a la paleta.
abstract final class AppTheme {
  static final light = _build(AppColors.claro);

  static ThemeData _build(AppColors colors) {
    const shape = AppShape.standard;
    final textTheme = AppTypography.textTheme(colors);
    const none = Colors.transparent;
    // Cada papel de Material toma un color de la paleta, sin generar otra
    // paleta de semilla ni contenedores con tonos intermedios.
    final scheme = ColorScheme.light(
      primary: colors.action,
      onPrimary: colors.onAction,
      primaryContainer: colors.surface,
      onPrimaryContainer: colors.action,
      primaryFixed: colors.surface,
      primaryFixedDim: colors.surface,
      onPrimaryFixed: colors.action,
      onPrimaryFixedVariant: colors.action,
      secondary: colors.action,
      onSecondary: colors.onAction,
      secondaryContainer: colors.surface,
      onSecondaryContainer: colors.action,
      secondaryFixed: colors.surface,
      secondaryFixedDim: colors.surface,
      onSecondaryFixed: colors.action,
      onSecondaryFixedVariant: colors.action,
      tertiary: colors.action,
      onTertiary: colors.onAction,
      tertiaryContainer: colors.surface,
      onTertiaryContainer: colors.action,
      tertiaryFixed: colors.surface,
      tertiaryFixedDim: colors.surface,
      onTertiaryFixed: colors.action,
      onTertiaryFixedVariant: colors.action,
      surface: colors.surface,
      onSurface: colors.text,
      onSurfaceVariant: colors.textMuted,
      surfaceDim: colors.background,
      surfaceBright: colors.surface,
      surfaceContainerLowest: colors.surface,
      surfaceContainerLow: colors.surface,
      surfaceContainer: colors.surface,
      surfaceContainerHigh: colors.surface,
      surfaceContainerHighest: colors.background,
      error: colors.error,
      onError: colors.onAction,
      errorContainer: colors.surface,
      onErrorContainer: colors.error,
      outline: colors.action,
      outlineVariant: colors.line,
      inverseSurface: colors.text,
      onInverseSurface: colors.surface,
      inversePrimary: colors.surface,
      shadow: none,
      scrim: none,
      surfaceTint: none,
    );
    final fieldBorder = AppFieldBorder(
      borderRadius: BorderRadius.circular(shape.control),
      borderSide: BorderSide(color: colors.action),
    );
    final focusRing = AppFocusRing.of(colors, radius: shape.control);
    Widget ringed(BuildContext _, Set<WidgetState> states, Widget? child) =>
        CustomPaint(
          foregroundPainter: states.contains(WidgetState.focused)
              ? focusRing
              : null,
          child: child,
        );
    final menuLabel = WidgetStateProperty.resolveWith<TextStyle?>(
      (states) => textTheme.bodyMedium!.copyWith(
        color: states.contains(WidgetState.disabled)
            ? colors.text
            : colors.action,
        fontWeight: AppTypography.medium,
        decoration:
            states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused)
            ? TextDecoration.underline
            : TextDecoration.none,
      ),
    );
    final noOverlay = const WidgetStatePropertyAll<Color?>(none);
    final layerShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(shape.control),
      side: BorderSide(color: colors.text, width: 2),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      extensions: [colors, shape],
      fontFamily: AppFonts.sans,
      textTheme: textTheme,
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.surface,
      cardColor: colors.surface,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: NoSplash.splashFactory,
      splashColor: none,
      highlightColor: none,
      hoverColor: none,
      focusColor: none,
      shadowColor: none,
      disabledColor: colors.text,
      dividerColor: colors.line,
      dividerTheme: DividerThemeData(
        color: colors.line,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.text,
        surfaceTintColor: none,
        shadowColor: none,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        surfaceTintColor: none,
        shadowColor: none,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(shape.card),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? colors.background
              : colors.surface,
        ),
        hoverColor: none,
        focusColor: none,
        border: fieldBorder,
        enabledBorder: fieldBorder,
        disabledBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: colors.line),
        ),
        focusedBorder: fieldBorder.copyWith(focusRing: focusRing),
        errorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: colors.error, width: 2),
        ),
        focusedErrorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: colors.error, width: 2),
          focusRing: focusRing,
        ),
        hintStyle: textTheme.bodyMedium!.copyWith(color: colors.textMuted),
        helperStyle: textTheme.bodySmall,
        errorStyle: textTheme.bodySmall!.copyWith(
          color: colors.error,
          fontWeight: AppTypography.medium,
        ),
        prefixIconColor: colors.action,
        suffixIconColor: colors.action,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.smd,
          vertical: 14,
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.action,
        selectionColor: colors.background,
        selectionHandleColor: colors.action,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surface,
        selectedColor: colors.action,
        disabledColor: colors.background,
        checkmarkColor: colors.onAction,
        // Marcado se invierte: texto blanco sobre el color de acción.
        labelStyle: textTheme.labelMedium!.copyWith(
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? colors.onAction
                : colors.action,
          ),
        ),
        secondaryLabelStyle: textTheme.labelMedium!.copyWith(
          color: colors.onAction,
        ),
        side: BorderSide(color: colors.action),
        elevation: 0,
        pressElevation: 0,
        shadowColor: none,
        selectedShadowColor: none,
        surfaceTintColor: none,
        iconTheme: IconThemeData(color: colors.action, size: 18),
      ),
      checkboxTheme: CheckboxThemeData(
        side: BorderSide(color: colors.action, width: 2),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return colors.background;
          return states.contains(WidgetState.selected)
              ? colors.action
              : colors.surface;
        }),
        checkColor: WidgetStatePropertyAll(colors.onAction),
        overlayColor: noOverlay,
        splashRadius: 0,
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? colors.text
              : colors.action,
        ),
        overlayColor: noOverlay,
        splashRadius: 0,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return colors.text;
          return states.contains(WidgetState.selected)
              ? colors.onAction
              : colors.action;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return colors.background;
          return states.contains(WidgetState.selected)
              ? colors.action
              : colors.surface;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? colors.text
              : colors.action,
        ),
        overlayColor: noOverlay,
        splashRadius: 0,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.brand,
        linearTrackColor: colors.background,
        circularTrackColor: colors.background,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: none,
        shadowColor: none,
        elevation: 0,
        barrierColor: none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(shape.card),
          side: BorderSide(color: colors.text, width: 2),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: none,
        shadowColor: none,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(shape.card),
          side: BorderSide(color: colors.text, width: 2),
        ),
        headerBackgroundColor: colors.surface,
        headerForegroundColor: colors.brand,
        dividerColor: colors.line,
        dayOverlayColor: noOverlay,
        yearOverlayColor: noOverlay,
        dayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return colors.textMuted;
          return states.contains(WidgetState.selected)
              ? colors.onAction
              : colors.action;
        }),
        dayBackgroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? colors.action : null,
        ),
        todayForegroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.onAction
              : colors.action,
        ),
        todayBackgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.action
              : colors.surface,
        ),
        todayBorder: BorderSide(color: colors.action, width: 2),
        yearForegroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.onAction
              : colors.action,
        ),
        yearBackgroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? colors.action : null,
        ),
        cancelButtonStyle: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(colors.action),
          overlayColor: noOverlay,
        ),
        confirmButtonStyle: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(colors.action),
          overlayColor: noOverlay,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.text,
        contentTextStyle: textTheme.bodyMedium!.copyWith(color: colors.surface),
        actionTextColor: colors.surface,
        closeIconColor: colors.surface,
        elevation: 0,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: colors.text,
          borderRadius: BorderRadius.circular(shape.control),
        ),
        textStyle: textTheme.bodySmall!.copyWith(color: colors.surface),
        waitDuration: const Duration(milliseconds: 400),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(colors.textMuted),
        trackColor: noOverlay,
        trackBorderColor: noOverlay,
        thickness: const WidgetStatePropertyAll(6),
        radius: const Radius.circular(3),
      ),
      iconTheme: IconThemeData(color: colors.text, size: 20),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? colors.text
                : colors.action,
          ),
          backgroundColor: noOverlay,
          overlayColor: noOverlay,
          shadowColor: noOverlay,
          surfaceTintColor: noOverlay,
          elevation: const WidgetStatePropertyAll(0),
          minimumSize: const WidgetStatePropertyAll(
            Size.square(AppSpacing.touchTarget),
          ),
          splashFactory: NoSplash.splashFactory,
          backgroundBuilder: ringed,
        ),
      ),
      // Opciones exclusivas (Lista / Organigrama): la elegida se invierte,
      // texto blanco sobre el color de acción; encima, las demás se subrayan.
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return colors.textMuted;
            return states.contains(WidgetState.selected)
                ? colors.onAction
                : colors.action;
          }),
          iconColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return colors.textMuted;
            return states.contains(WidgetState.selected)
                ? colors.onAction
                : colors.action;
          }),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return colors.background;
            }
            return states.contains(WidgetState.selected)
                ? colors.action
                : colors.surface;
          }),
          side: WidgetStateProperty.resolveWith(
            (states) => BorderSide(
              color: states.contains(WidgetState.disabled)
                  ? colors.textMuted
                  : colors.action,
            ),
          ),
          textStyle: WidgetStateProperty.resolveWith(
            (states) => textTheme.labelLarge!.copyWith(
              decoration:
                  states.contains(WidgetState.hovered) &&
                      !states.contains(WidgetState.selected) &&
                      !states.contains(WidgetState.disabled)
                  ? TextDecoration.underline
                  : TextDecoration.none,
            ),
          ),
          overlayColor: noOverlay,
          shadowColor: noOverlay,
          surfaceTintColor: noOverlay,
          elevation: const WidgetStatePropertyAll(0),
          minimumSize: const WidgetStatePropertyAll(
            Size(0, AppSpacing.controlHeight),
          ),
          splashFactory: NoSplash.splashFactory,
          backgroundBuilder: ringed,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? colors.textMuted
                : colors.action,
          ),
          overlayColor: noOverlay,
          minimumSize: const WidgetStatePropertyAll(
            Size(0, AppSpacing.controlHeight),
          ),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
          splashFactory: NoSplash.splashFactory,
          backgroundBuilder: ringed,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          overlayColor: noOverlay,
          elevation: const WidgetStatePropertyAll(0),
          splashFactory: NoSplash.splashFactory,
          backgroundBuilder: ringed,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          overlayColor: noOverlay,
          elevation: const WidgetStatePropertyAll(0),
          splashFactory: NoSplash.splashFactory,
          backgroundBuilder: ringed,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          overlayColor: noOverlay,
          elevation: const WidgetStatePropertyAll(0),
          shadowColor: noOverlay,
          splashFactory: NoSplash.splashFactory,
          backgroundBuilder: ringed,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colors.surface,
        surfaceTintColor: none,
        shadowColor: none,
        elevation: 0,
        shape: layerShape,
        labelTextStyle: menuLabel,
        iconColor: colors.action,
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(colors.surface),
          surfaceTintColor: noOverlay,
          shadowColor: noOverlay,
          elevation: const WidgetStatePropertyAll(0),
          shape: WidgetStatePropertyAll(layerShape),
        ),
      ),
      menuButtonTheme: MenuButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(colors.action),
          overlayColor: noOverlay,
          textStyle: menuLabel,
          minimumSize: const WidgetStatePropertyAll(
            Size(0, AppSpacing.controlHeight),
          ),
          backgroundBuilder: ringed,
        ),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(colors.surface),
          surfaceTintColor: noOverlay,
          shadowColor: noOverlay,
          elevation: const WidgetStatePropertyAll(0),
          shape: WidgetStatePropertyAll(layerShape),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colors.action,
        textColor: colors.text,
        selectedColor: colors.onAction,
        selectedTileColor: colors.action,
        tileColor: colors.surface,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: colors.action,
        unselectedLabelColor: colors.action,
        indicatorColor: colors.action,
        dividerColor: colors.line,
        overlayColor: noOverlay,
        splashFactory: NoSplash.splashFactory,
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStatePropertyAll(colors.background),
        dataRowColor: WidgetStatePropertyAll(colors.surface),
        dividerThickness: 1,
        headingTextStyle: textTheme.labelSmall,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: colors.menuBackground,
        surfaceTintColor: none,
        shadowColor: none,
        scrimColor: none,
        elevation: 0,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: none,
        shadowColor: none,
        modalBarrierColor: none,
        elevation: 0,
        modalElevation: 0,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: AppPageTransitionsBuilder(),
          TargetPlatform.iOS: AppPageTransitionsBuilder(),
          TargetPlatform.windows: AppPageTransitionsBuilder(),
          TargetPlatform.linux: AppPageTransitionsBuilder(),
          TargetPlatform.macOS: AppPageTransitionsBuilder(),
          TargetPlatform.fuchsia: AppPageTransitionsBuilder(),
        },
      ),
    );
  }
}
