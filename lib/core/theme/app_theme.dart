import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';

/// Centralized Material 3 theme configuration for Learnora.
///
/// Embodies Tactile Editorial Minimalism with clean white cards, hairline
/// borders, subtle shadows, restrained indigo accents, and clear typography.
///
/// Note on Typography:
/// Headings specify `Plus Jakarta Sans` and body/metadata specify `Inter`,
/// paired with [AppConstants.headingFontFallback] and
/// [AppConstants.bodyFontFallback]. Because the `google_fonts` package is not
/// declared in `pubspec.yaml`, this theme configures the font families with
/// system fallbacks so the app compiles and renders cleanly offline. Once
/// `google_fonts` or local font assets are added, update [_headingStyle] and
/// [_bodyStyle] in this single file.
abstract final class AppTheme {
  // ---------------------------------------------------------------------------
  // Color Scheme
  // ---------------------------------------------------------------------------

  /// Official light [ColorScheme] mapped directly from [AppColors].
  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primaryIndigo,
    onPrimary: AppColors.onPrimary,
    primaryContainer: AppColors.accentLavender,
    onPrimaryContainer: AppColors.primaryIndigo,
    secondary: AppColors.gradientEnd,
    onSecondary: AppColors.onPrimary,
    secondaryContainer: AppColors.subtleSurface,
    onSecondaryContainer: AppColors.primaryText,
    tertiary: AppColors.success,
    onTertiary: AppColors.onSuccess,
    tertiaryContainer: AppColors.successBackground,
    onTertiaryContainer: AppColors.onSuccessBackground,
    error: AppColors.error,
    onError: AppColors.onError,
    errorContainer: AppColors.errorBackground,
    onErrorContainer: AppColors.error,
    surface: AppColors.surface,
    onSurface: AppColors.primaryText,
    onSurfaceVariant: AppColors.secondaryText,
    surfaceContainerLowest: AppColors.surface,
    surfaceContainerLow: AppColors.background,
    surfaceContainer: AppColors.subtleSurface,
    surfaceContainerHigh: AppColors.subtleSurface,
    surfaceContainerHighest: AppColors.accentLavender,
    outline: AppColors.border,
    outlineVariant: AppColors.border,
    shadow: AppColors.cardShadow,
    scrim: AppColors.scrim,
    inverseSurface: AppColors.primaryText,
    onInverseSurface: AppColors.surface,
    inversePrimary: AppColors.accentLavender,
    surfaceTint: Colors.transparent,
  );

  // ---------------------------------------------------------------------------
  // Typography
  // ---------------------------------------------------------------------------

  static TextStyle _headingStyle({
    required double fontSize,
    required FontWeight fontWeight,
    required double height,
    double letterSpacing = 0.0,
    Color color = AppColors.primaryText,
  }) {
    return TextStyle(
      fontFamily: AppConstants.headingFontFamily,
      fontFamilyFallback: AppConstants.headingFontFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  static TextStyle _bodyStyle({
    required double fontSize,
    required FontWeight fontWeight,
    required double height,
    double letterSpacing = 0.0,
    Color color = AppColors.primaryText,
  }) {
    return TextStyle(
      fontFamily: AppConstants.bodyFontFamily,
      fontFamilyFallback: AppConstants.bodyFontFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  /// Inter Medium style dedicated to editorial metadata, timestamps, and badges.
  static final TextStyle metadataTextStyle = _bodyStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.35,
    letterSpacing: 0.1,
    color: AppColors.secondaryText,
  );

  /// Subtle metadata variant using [AppColors.tertiaryText].
  static final TextStyle subtleMetadataTextStyle = metadataTextStyle.copyWith(
    color: AppColors.tertiaryText,
  );

  /// Centralized typography hierarchy:
  /// - Headings (`display*`, `headline*`, `title*`): Plus Jakarta Sans
  /// - Body (`body*`): Inter
  /// - Metadata & labels (`label*`): Inter Medium / SemiBold
  static final TextTheme textTheme = TextTheme(
    displayLarge: _headingStyle(
      fontSize: 36,
      fontWeight: FontWeight.w700,
      height: 1.15,
      letterSpacing: -0.6,
    ),
    displayMedium: _headingStyle(
      fontSize: 32,
      fontWeight: FontWeight.w700,
      height: 1.18,
      letterSpacing: -0.5,
    ),
    displaySmall: _headingStyle(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      height: 1.2,
      letterSpacing: -0.4,
    ),
    headlineLarge: _headingStyle(
      fontSize: 26,
      fontWeight: FontWeight.w700,
      height: 1.22,
      letterSpacing: -0.35,
    ),
    headlineMedium: _headingStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 1.25,
      letterSpacing: -0.3,
    ),
    headlineSmall: _headingStyle(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      height: 1.3,
      letterSpacing: -0.2,
    ),
    titleLarge: _headingStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      height: 1.3,
      letterSpacing: -0.15,
    ),
    titleMedium: _headingStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.35,
      letterSpacing: -0.1,
    ),
    titleSmall: _headingStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.35,
    ),
    bodyLarge: _bodyStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.5,
      color: AppColors.primaryText,
    ),
    bodyMedium: _bodyStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.5,
      color: AppColors.secondaryText,
    ),
    bodySmall: _bodyStyle(
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.45,
      color: AppColors.secondaryText,
    ),
    labelLarge: _bodyStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      height: 1.25,
      color: AppColors.primaryText,
    ),
    labelMedium: metadataTextStyle,
    labelSmall: _bodyStyle(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      height: 1.3,
      letterSpacing: 0.2,
      color: AppColors.tertiaryText,
    ),
  );

  // ---------------------------------------------------------------------------
  // Tactile Container Decorations
  // ---------------------------------------------------------------------------

  /// Standard white editorial card with hairline border and subtle shadow.
  static final BoxDecoration standardCardDecoration = BoxDecoration(
    color: AppColors.surface,
    borderRadius: AppConstants.cardBorderRadius,
    border: Border.fromBorderSide(AppConstants.thinBorderSide),
    boxShadow: AppConstants.cardShadow,
  );

  /// Featured white hero card with `20dp` radius and soft elevation.
  static final BoxDecoration heroCardDecoration = BoxDecoration(
    color: AppColors.surface,
    borderRadius: AppConstants.heroBorderRadius,
    border: Border.fromBorderSide(AppConstants.thinBorderSide),
    boxShadow: AppConstants.cardShadow,
  );

  /// Restrained indigo gradient hero surface for primary progress callouts.
  static final BoxDecoration primaryHeroDecoration = BoxDecoration(
    gradient: AppColors.primaryGradient,
    borderRadius: AppConstants.heroBorderRadius,
    boxShadow: AppConstants.heroShadow,
  );

  /// Recessed subtle surface container for pill groups and secondary blocks.
  static final BoxDecoration subtleContainerDecoration = BoxDecoration(
    color: AppColors.subtleSurface,
    borderRadius: AppConstants.cardBorderRadius,
    border: Border.fromBorderSide(AppConstants.thinBorderSide),
  );

  // ---------------------------------------------------------------------------
  // Light Theme
  // ---------------------------------------------------------------------------

  /// Primary Material 3 light theme for Learnora.
  static ThemeData get lightTheme {
    final InputBorder defaultInputBorder = OutlineInputBorder(
      borderRadius: AppConstants.inputBorderRadius,
      borderSide: AppConstants.thinBorderSide,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: lightColorScheme,
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.background,
      dividerColor: AppColors.border,
      shadowColor: AppColors.cardShadow,
      splashColor: AppColors.indigoTintSubtle,
      highlightColor: AppColors.indigoTintSubtle,
      hoverColor: AppColors.indigoTintSubtle,
      splashFactory: InkRipple.splashFactory,
      fontFamily: AppConstants.bodyFontFamily,
      fontFamilyFallback: AppConstants.bodyFontFallback,
      textTheme: textTheme,
      iconTheme: const IconThemeData(
        color: AppColors.primaryIndigo,
        size: AppConstants.iconSizeMedium,
      ),
      primaryIconTheme: const IconThemeData(
        color: AppColors.primaryIndigo,
        size: AppConstants.iconSizeMedium,
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primaryText,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: AppConstants.screenHorizontalPadding,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: const IconThemeData(
          color: AppColors.primaryText,
          size: AppConstants.iconSizeMedium,
        ),
        actionsIconTheme: const IconThemeData(
          color: AppColors.primaryIndigo,
          size: AppConstants.iconSizeMedium,
        ),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      cardTheme: const CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: AppColors.cardShadow,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: AppConstants.cardBorderRadius,
          side: AppConstants.thinBorderSide,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryIndigo,
          foregroundColor: AppColors.onPrimary,
          disabledBackgroundColor: AppColors.subtleSurface,
          disabledForegroundColor: AppColors.tertiaryText,
          shadowColor: AppColors.indigoShadow,
          elevation: 0,
          minimumSize: const Size(0, AppConstants.buttonHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.space20,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppConstants.buttonBorderRadius,
          ),
          textStyle: textTheme.labelLarge?.copyWith(color: AppColors.onPrimary),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryIndigo,
          foregroundColor: AppColors.onPrimary,
          disabledBackgroundColor: AppColors.subtleSurface,
          disabledForegroundColor: AppColors.tertiaryText,
          elevation: 0,
          minimumSize: const Size(0, AppConstants.buttonHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.space20,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppConstants.buttonBorderRadius,
          ),
          textStyle: textTheme.labelLarge?.copyWith(color: AppColors.onPrimary),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.primaryText,
          disabledForegroundColor: AppColors.tertiaryText,
          side: AppConstants.thinBorderSide,
          minimumSize: const Size(0, AppConstants.buttonHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.space20,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppConstants.buttonBorderRadius,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primaryIndigo,
          disabledForegroundColor: AppColors.tertiaryText,
          minimumSize: const Size(0, AppConstants.compactButtonHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.space12,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppConstants.buttonBorderRadius,
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            color: AppColors.primaryIndigo,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: AppColors.primaryIndigo,
          disabledForegroundColor: AppColors.tertiaryText,
          shape: const RoundedRectangleBorder(
            borderRadius: AppConstants.chipBorderRadius,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppConstants.space16,
          vertical: AppConstants.space16,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.tertiaryText,
        ),
        labelStyle: textTheme.bodyMedium,
        floatingLabelStyle: textTheme.labelMedium?.copyWith(
          color: AppColors.primaryIndigo,
        ),
        errorStyle: textTheme.labelSmall?.copyWith(color: AppColors.error),
        prefixIconColor: AppColors.primaryIndigo,
        suffixIconColor: AppColors.secondaryText,
        border: defaultInputBorder,
        enabledBorder: defaultInputBorder,
        disabledBorder: defaultInputBorder,
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppConstants.inputBorderRadius,
          borderSide: BorderSide(
            color: AppColors.primaryIndigo,
            width: AppConstants.focusedBorderWidth,
          ),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: AppConstants.inputBorderRadius,
          borderSide: BorderSide(
            color: AppColors.error,
            width: AppConstants.borderWidth,
          ),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: AppConstants.inputBorderRadius,
          borderSide: BorderSide(
            color: AppColors.error,
            width: AppConstants.focusedBorderWidth,
          ),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primaryIndigo,
        linearTrackColor: AppColors.subtleSurface,
        circularTrackColor: AppColors.subtleSurface,
        linearMinHeight: AppConstants.progressBarHeight,
        borderRadius: AppConstants.pillBorderRadius,
        strokeCap: StrokeCap.round,
        stopIndicatorColor: Colors.transparent,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.subtleSurface,
        selectedColor: AppColors.accentLavender,
        disabledColor: AppColors.subtleSurface,
        secondarySelectedColor: AppColors.accentLavender,
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.space12,
          vertical: AppConstants.space4,
        ),
        side: AppConstants.thinBorderSide,
        shape: const RoundedRectangleBorder(
          borderRadius: AppConstants.chipBorderRadius,
        ),
        labelStyle: metadataTextStyle,
        secondaryLabelStyle: metadataTextStyle.copyWith(
          color: AppColors.primaryIndigo,
        ),
        showCheckmark: false,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: AppConstants.borderWidth,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        tileColor: Colors.transparent,
        iconColor: AppColors.primaryIndigo,
        textColor: AppColors.primaryText,
        titleTextStyle: textTheme.titleSmall,
        subtitleTextStyle: textTheme.bodySmall,
        leadingAndTrailingTextStyle: metadataTextStyle,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppConstants.cardPadding,
          vertical: AppConstants.space4,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: AppConstants.cardBorderRadius,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primaryIndigo,
        unselectedItemColor: AppColors.tertiaryText,
        selectedLabelStyle: metadataTextStyle.copyWith(
          color: AppColors.primaryIndigo,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: textTheme.labelSmall,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.accentLavender,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
          if (states.contains(WidgetState.selected)) {
            return metadataTextStyle.copyWith(
              color: AppColors.primaryIndigo,
              fontWeight: FontWeight.w600,
            );
          }
          return metadataTextStyle.copyWith(color: AppColors.tertiaryText);
        }),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(
              color: AppColors.primaryIndigo,
              size: AppConstants.iconSizeMedium,
            );
          }
          return const IconThemeData(
            color: AppColors.tertiaryText,
            size: AppConstants.iconSizeMedium,
          );
        }),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.primaryIndigo,
        unselectedLabelColor: AppColors.secondaryText,
        labelStyle: textTheme.titleSmall?.copyWith(
          color: AppColors.primaryIndigo,
        ),
        unselectedLabelStyle: textTheme.titleSmall?.copyWith(
          color: AppColors.secondaryText,
          fontWeight: FontWeight.w500,
        ),
        indicatorColor: AppColors.primaryIndigo,
        dividerColor: AppColors.border,
        indicatorSize: TabBarIndicatorSize.label,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        modalBackgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalElevation: 0,
        showDragHandle: true,
        dragHandleColor: AppColors.border,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppConstants.heroRadius),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
        shape: const RoundedRectangleBorder(
          borderRadius: AppConstants.heroBorderRadius,
          side: AppConstants.thinBorderSide,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.primaryText,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.surface,
        ),
        actionTextColor: AppColors.accentLavender,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: AppConstants.cardBorderRadius,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.onPrimary;
          }
          return AppColors.secondaryText;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryIndigo;
          }
          return AppColors.subtleSurface;
        }),
        trackOutlineColor: WidgetStateProperty.all(AppColors.border),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryIndigo;
          }
          return AppColors.surface;
        }),
        checkColor: WidgetStateProperty.all(AppColors.onPrimary),
        side: const BorderSide(
          color: AppColors.tertiaryText,
          width: AppConstants.focusedBorderWidth,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(
            backgroundColor: AppColors.background,
          ),
          TargetPlatform.fuchsia: FadeForwardsPageTransitionsBuilder(
            backgroundColor: AppColors.background,
          ),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(
            backgroundColor: AppColors.background,
          ),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(
            backgroundColor: AppColors.background,
          ),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}
