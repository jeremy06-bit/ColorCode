import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';
import 'app_dimensions.dart';
import 'app_radius.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// ColorCode Material 3 Theme Configuration (Single Source of Truth)
/// Default: Workshop Daylight (Light) + Paint Booth Low-Light (Dark)
abstract final class AppTheme {
  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.petrolPrimary,
      onPrimary: AppColors.pureWhite,
      primaryContainer: AppColors.petrolTint,
      onPrimaryContainer: AppColors.petrolDeep,
      secondary: AppColors.ochreAccent,
      onSecondary: AppColors.petrolDeep,
      secondaryContainer: AppColors.ochreSoft,
      onSecondaryContainer: AppColors.ochreInk,
      tertiary: AppColors.petrolMid,
      onTertiary: AppColors.pureWhite,
      tertiaryContainer: AppColors.petrolTint,
      onTertiaryContainer: AppColors.petrolDeep,
      error: AppColors.error,
      onError: AppColors.pureWhite,
      errorContainer: AppColors.errorBg,
      onErrorContainer: AppColors.error,
      surface: AppColors.alabasterCanvas,
      onSurface: AppColors.inkPrimary,
      surfaceContainerLowest: AppColors.pureWhite,
      surfaceContainerLow: AppColors.alabasterCanvas,
      surfaceContainer: AppColors.warmSurface,
      surfaceContainerHigh: Color(0xFFEAE7DF),
      surfaceContainerHighest: Color(0xFFE2DFD6),
      onSurfaceVariant: AppColors.inkSecondary,
      outline: AppColors.warmBorder,
      outlineVariant: AppColors.warmBorder,
      shadow: Color(0x14052E34),
      scrim: Color(0x66052E34),
      inverseSurface: AppColors.petrolDeep,
      onInverseSurface: AppColors.pureWhite,
      inversePrimary: AppColors.ochreAccent,
    );

    final textTheme = AppTypography.buildTextTheme(
      primary: AppColors.inkPrimary,
      secondary: AppColors.inkSecondary,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.alabasterCanvas,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.petrolDeep,
        foregroundColor: AppColors.pureWhite,
        toolbarHeight: AppDimensions.appBarHeight,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: AppColors.pureWhite,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: const IconThemeData(
          color: AppColors.pureWhite,
          size: AppDimensions.iconMd,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.pureWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardBorderRadius,
          side: const BorderSide(color: AppColors.warmBorder, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.warmBorder,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.pureWhite,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        constraints: const BoxConstraints(
          minHeight: AppDimensions.standardControlHeight,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(color: AppColors.inkSecondary),
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
        prefixIconColor: AppColors.petrolPrimary,
        suffixIconColor: AppColors.inkSecondary,
        border: OutlineInputBorder(
          borderRadius: AppRadius.controlBorderRadius,
          borderSide: const BorderSide(color: AppColors.warmBorder, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.controlBorderRadius,
          borderSide: const BorderSide(color: AppColors.warmBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.controlBorderRadius,
          borderSide: const BorderSide(color: AppColors.petrolPrimary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.controlBorderRadius,
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.controlBorderRadius,
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.petrolPrimary,
          foregroundColor: AppColors.pureWhite,
          disabledBackgroundColor: AppColors.warmBorder,
          disabledForegroundColor: AppColors.inkMuted,
          minimumSize: const Size(
            AppDimensions.minTouchTarget,
            AppDimensions.standardControlHeight,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.controlBorderRadius),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.petrolPrimary,
          disabledForegroundColor: AppColors.inkMuted,
          side: const BorderSide(color: AppColors.petrolPrimary, width: 1.25),
          minimumSize: const Size(
            AppDimensions.minTouchTarget,
            AppDimensions.standardControlHeight,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.controlBorderRadius),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 14.5,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.petrolPrimary,
          disabledForegroundColor: AppColors.inkMuted,
          minimumSize: const Size(
            AppDimensions.minTouchTarget,
            AppDimensions.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.controlBorderRadius),
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(
            AppDimensions.minTouchTarget,
            AppDimensions.minTouchTarget,
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(AppDimensions.minTouchTarget, AppDimensions.minTouchTarget),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return AppColors.petrolDeep;
            return AppColors.pureWhite;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return AppColors.ochreAccent;
            return AppColors.inkPrimary;
          }),
          side: const WidgetStatePropertyAll(
            BorderSide(color: AppColors.warmBorder),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: AppRadius.controlBorderRadius),
          ),
          textStyle: WidgetStatePropertyAll(
            textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.ochreAccent,
        foregroundColor: AppColors.petrolDeep,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.controlBorderRadius),
        extendedTextStyle: textTheme.labelLarge?.copyWith(
          color: AppColors.petrolDeep,
          fontWeight: FontWeight.w700,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.pureWhite,
        selectedColor: AppColors.petrolTint,
        disabledColor: AppColors.warmSurface,
        labelStyle: textTheme.labelMedium?.copyWith(color: AppColors.inkPrimary),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(color: AppColors.petrolDeep),
        side: const BorderSide(color: AppColors.warmBorder),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.chipBorderRadius),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xxs,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.ochreAccent,
        unselectedLabelColor: AppColors.pureWhite.withValues(alpha: 0.72),
        indicatorColor: AppColors.ochreAccent,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        unselectedLabelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w500),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.pureWhite,
        indicatorColor: AppColors.petrolTint,
        surfaceTintColor: Colors.transparent,
        height: AppDimensions.bottomNavHeight,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            color: selected ? AppColors.petrolDeep : AppColors.inkSecondary,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.pureWhite,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.controlBorderRadius,
          side: const BorderSide(color: AppColors.warmBorder),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.pureWhite;
          return AppColors.inkSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.petrolPrimary;
          return AppColors.warmBorder;
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.petrolDeep,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: AppColors.pureWhite),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.controlBorderRadius),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.pureWhite,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.modalBorderRadius),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.pureWhite,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.sheetTopBorderRadius,
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: AppColors.petrolPrimary,
        textColor: AppColors.inkPrimary,
        subtitleTextStyle: textTheme.bodySmall,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xxs,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.petrolPrimary,
        linearTrackColor: AppColors.petrolTint,
      ),
    );
  }

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.darkPrimary,
      onPrimary: AppColors.darkCanvas,
      primaryContainer: AppColors.darkElevated,
      onPrimaryContainer: AppColors.darkInkPrimary,
      secondary: AppColors.darkSecondary,
      onSecondary: AppColors.petrolDeep,
      secondaryContainer: Color(0xFF3E3007),
      onSecondaryContainer: AppColors.ochreSoft,
      tertiary: AppColors.petrolMid,
      onTertiary: AppColors.pureWhite,
      error: Color(0xFFF87171),
      onError: AppColors.darkCanvas,
      errorContainer: Color(0xFF450A0A),
      onErrorContainer: Color(0xFFFEE2E2),
      surface: AppColors.darkCanvas,
      onSurface: AppColors.darkInkPrimary,
      surfaceContainerLowest: AppColors.darkSurface,
      surfaceContainer: AppColors.darkSurface,
      surfaceContainerHighest: AppColors.darkElevated,
      onSurfaceVariant: AppColors.darkInkSecondary,
      outline: AppColors.darkBorder,
      outlineVariant: AppColors.darkBorder,
    );

    final textTheme = AppTypography.buildTextTheme(
      primary: AppColors.darkInkPrimary,
      secondary: AppColors.darkInkSecondary,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.darkCanvas,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.petrolDeep,
        foregroundColor: AppColors.darkInkPrimary,
        toolbarHeight: AppDimensions.appBarHeight,
        elevation: 0,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: AppColors.darkInkPrimary),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardBorderRadius,
          side: const BorderSide(color: AppColors.darkBorder),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.darkSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.modalBorderRadius),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.darkSurface,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.sheetTopBorderRadius,
        ),
      ),
    );
  }
}
