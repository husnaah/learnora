import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Centralized layout, spacing, shape, typography, and motion constants for Learnora.
///
/// Reflects the Tactile Editorial Minimalism specification so spacing, corners,
/// borders, shadows, and lightweight animations stay consistent across the app.
abstract final class AppConstants {
  // ---------------------------------------------------------------------------
  // Official Spacing & Layout Scale
  // ---------------------------------------------------------------------------

  /// Horizontal screen margin (`20dp`).
  static const double screenHorizontalPadding = 20.0;

  /// Internal padding for standard content cards (`16dp`).
  static const double cardPadding = 16.0;

  /// Internal padding for featured hero cards (`20dp`).
  static const double heroCardPadding = 20.0;

  /// Vertical breathing room between major page sections (`28dp`).
  static const double sectionSpacing = 28.0;

  /// Vertical or horizontal gap between list and card items (`12dp`).
  static const double listSpacing = 12.0;

  // Supporting micro-spacing scale for compact internal alignment.
  static const double space4 = 4.0;
  static const double space8 = 8.0;
  static const double space12 = listSpacing;
  static const double space16 = cardPadding;
  static const double space20 = screenHorizontalPadding;
  static const double space24 = 24.0;
  static const double space28 = sectionSpacing;
  static const double space32 = 32.0;

  /// Standard horizontal screen padding helper.
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: screenHorizontalPadding,
  );

  /// Standard card content padding helper (`16dp` all around).
  static const EdgeInsets cardContentPadding = EdgeInsets.all(cardPadding);

  /// Hero card content padding helper (`20dp` all around).
  static const EdgeInsets heroCardContentPadding = EdgeInsets.all(
    heroCardPadding,
  );

  // ---------------------------------------------------------------------------
  // Corner Radii & Shapes
  // ---------------------------------------------------------------------------

  /// Standard card corner radius (`16dp`).
  static const double cardRadius = 16.0;

  /// Featured hero card, modal, and dialog corner radius (`20dp`).
  static const double heroRadius = 20.0;

  /// Consistent rounded corner radius for buttons and form inputs (`14dp`).
  static const double buttonRadius = 14.0;

  /// Consistent rounded corner radius for text fields (`14dp`).
  static const double inputRadius = 14.0;

  /// Corner radius for compact chips and metadata pills (`10dp`).
  static const double chipRadius = 10.0;

  /// Fully rounded pill radius for progress bars and status badges.
  static const double pillRadius = 999.0;

  static const BorderRadius cardBorderRadius = BorderRadius.all(
    Radius.circular(cardRadius),
  );
  static const BorderRadius heroBorderRadius = BorderRadius.all(
    Radius.circular(heroRadius),
  );
  static const BorderRadius buttonBorderRadius = BorderRadius.all(
    Radius.circular(buttonRadius),
  );
  static const BorderRadius inputBorderRadius = BorderRadius.all(
    Radius.circular(inputRadius),
  );
  static const BorderRadius chipBorderRadius = BorderRadius.all(
    Radius.circular(chipRadius),
  );
  static const BorderRadius pillBorderRadius = BorderRadius.all(
    Radius.circular(pillRadius),
  );

  // ---------------------------------------------------------------------------
  // Component Sizing & Borders
  // ---------------------------------------------------------------------------

  /// Standard primary and secondary button height (`52dp`).
  static const double buttonHeight = 52.0;

  /// Compact button height for inline or secondary actions (`44dp`).
  static const double compactButtonHeight = 44.0;

  /// Hairline border width for cards, inputs, and dividers (`1dp`).
  static const double borderWidth = 1.0;

  /// Focused input border width (`1.5dp`).
  static const double focusedBorderWidth = 1.5;

  /// Linear progress indicator height (`8dp`).
  static const double progressBarHeight = 8.0;

  /// Icon sizes for clean, consistent indigo iconography.
  static const double iconSizeSmall = 18.0;
  static const double iconSizeMedium = 22.0;
  static const double iconSizeLarge = 24.0;

  // ---------------------------------------------------------------------------
  // Tactile Elevation & Borders
  // ---------------------------------------------------------------------------

  /// Very subtle elevation shadow for clean white cards.
  static const List<BoxShadow> cardShadow = <BoxShadow>[
    BoxShadow(
      color: AppColors.cardShadow,
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  /// Restrained shadow for featured hero containers and elevated cards.
  static const List<BoxShadow> heroShadow = <BoxShadow>[
    BoxShadow(
      color: AppColors.indigoShadow,
      blurRadius: 20,
      offset: Offset(0, 8),
      spreadRadius: -2,
    ),
  ];

  /// Standard thin border side using [AppColors.border].
  static const BorderSide thinBorderSide = BorderSide(
    color: AppColors.border,
    width: borderWidth,
  );

  // ---------------------------------------------------------------------------
  // Typography Families & Fallbacks
  // ---------------------------------------------------------------------------

  /// Editorial heading font family.
  static const String headingFontFamily = 'Plus Jakarta Sans';

  /// Clean body and metadata font family.
  static const String bodyFontFamily = 'Inter';

  /// Ordered fallback chain for headings when web/bundled fonts are unavailable.
  static const List<String> headingFontFallback = <String>[
    'Inter',
    'SF Pro Display',
    'Roboto',
    'sans-serif',
  ];

  /// Ordered fallback chain for body and metadata copy.
  static const List<String> bodyFontFallback = <String>[
    'SF Pro Text',
    'Roboto',
    'sans-serif',
  ];

  // ---------------------------------------------------------------------------
  // Lightweight Animation Tokens
  // ---------------------------------------------------------------------------

  /// Fast micro-interaction duration (e.g., card press scale, icon state).
  static const Duration animationFast = Duration(milliseconds: 180);

  /// Standard transition duration for [AnimatedSwitcher] and stateful surfaces.
  static const Duration animationNormal = Duration(milliseconds: 280);

  /// Smooth entrance duration for larger layout reveals.
  static const Duration animationSlow = Duration(milliseconds: 420);

  /// Smooth progress bar and ring animation duration.
  static const Duration progressAnimationDuration = Duration(milliseconds: 550);

  /// Primary easing curve for gentle, tactile deceleration.
  static const Curve curveStandard = Curves.easeOutCubic;

  /// Emphasized curve for route transitions and prominent state changes.
  static const Curve curveEmphasized = Curves.fastOutSlowIn;

  /// Subtle scale factor for tactile card press interactions.
  static const double cardPressScale = 0.985;
}
