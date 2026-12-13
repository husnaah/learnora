import 'package:flutter/material.dart';

/// Official color tokens for Learnora's Tactile Editorial Minimalism design system.
///
/// All UI colors, semantic accents, subtle shadows, and restrained gradients
/// should be referenced from this file rather than hardcoding hex values.
abstract final class AppColors {
  // ---------------------------------------------------------------------------
  // Official Core Palette
  // ---------------------------------------------------------------------------

  /// Primary canvas background (`#F7F8FC`).
  static const Color background = Color(0xFFF7F8FC);

  /// Clean elevated card and sheet surface (`#FFFFFF`).
  static const Color surface = Color(0xFFFFFFFF);

  /// Secondary recessed surface for pills, tracks, and subtle containers (`#EEF0F8`).
  static const Color subtleSurface = Color(0xFFEEF0F8);

  /// Primary brand indigo (`#4F46E5`).
  static const Color primaryIndigo = Color(0xFF4F46E5);

  /// Electric sky blue start stop for hero banner gradients (`#1CB0F6`).
  static const Color electricSky = Color(0xFF1CB0F6);

  /// Vibrant royal blue mid/progress accent (`#2563EB`).
  static const Color royalBlue = Color(0xFF2563EB);

  /// Coral-red accent for hero CTA play badges (`#FF5A5F`).
  static const Color coralAccent = Color(0xFFFF5A5F);

  /// Deep midnight navy for active pills and crisp headlines (`#0F172A`).
  static const Color midnightNavy = Color(0xFF0F172A);

  /// Cool slate ink for inactive pill labels (`#334155`).
  static const Color slate700 = Color(0xFF334155);

  /// Crisp editorial border for pill buttons and compact cards (`#E2E8F0`).
  static const Color slateBorder = Color(0xFFE2E8F0);

  /// Secondary indigo used as the end stop in restrained gradients (`#6366F1`).
  static const Color gradientEnd = Color(0xFF6366F1);

  /// Soft lavender highlight for active states, badges, and selections (`#E0E7FF`).
  static const Color accentLavender = Color(0xFFE0E7FF);

  /// High-contrast editorial ink for headings and primary copy (`#111827`).
  static const Color primaryText = Color(0xFF111827);

  /// Muted slate for supporting copy and secondary labels (`#6B7280`).
  static const Color secondaryText = Color(0xFF6B7280);

  /// Lightest readable ink for captions, placeholders, and hints (`#9CA3AF`).
  static const Color tertiaryText = Color(0xFF9CA3AF);

  /// Positive progress and completion indicator color (`#10B981`).
  static const Color success = Color(0xFF10B981);

  /// Soft emerald fill for positive badges and completion banners (`#D1FAE5`).
  static const Color successBackground = Color(0xFFD1FAE5);

  /// Hairline structural border for crisp card separation (`#F1F5F9`).
  static const Color border = Color(0xFFF1F5F9);

  // ---------------------------------------------------------------------------
  // Semantic & Interaction Tokens
  // ---------------------------------------------------------------------------

  /// Foreground ink on solid [primaryIndigo] surfaces.
  static const Color onPrimary = Color(0xFFFFFFFF);

  /// Foreground ink on [success] surfaces.
  static const Color onSuccess = Color(0xFFFFFFFF);

  /// Deep emerald ink for readable labels on [successBackground].
  static const Color onSuccessBackground = Color(0xFF065F46);

  /// Error and destructive feedback color.
  static const Color error = Color(0xFFEF4444);

  /// Soft tint for error containers and banners.
  static const Color errorBackground = Color(0xFFFEE2E2);

  /// Foreground ink on [error] surfaces.
  static const Color onError = Color(0xFFFFFFFF);

  /// Disabled control and placeholder foreground.
  static const Color disabled = Color(0xFFD1D5DB);

  /// Modal barrier scrim tinted with [primaryText] at 32% opacity.
  static const Color scrim = Color(0x52111827);

  /// Ultra-subtle ambient shadow (~4% opacity) for standard white cards.
  static const Color cardShadow = Color(0x0A111827);

  /// Restrained indigo shadow (~10% opacity) for hero cards and primary CTAs.
  static const Color indigoShadow = Color(0x1A4F46E5);

  /// Floating navigation bar ambient shadow (~8% opacity).
  static const Color floatingNavShadow = Color(0x14111827);

  /// Subtle indigo wash (~5% opacity) for hover, press, and ripple feedback.
  static const Color indigoTintSubtle = Color(0x0D4F46E5);

  /// Deep violet gradient stop for featured learning hero cards.
  static const Color violetAccent = Color(0xFF7C3AED);

  // ---------------------------------------------------------------------------
  // Pastel Category Surfaces & Ink Accents
  // ---------------------------------------------------------------------------

  static const Color pastelLavender = Color(0xFFF3F0FF);
  static const Color pastelLavenderInk = Color(0xFF6D28D9);

  static const Color pastelSky = Color(0xFFEEF4FF);
  static const Color pastelSkyInk = Color(0xFF2563EB);

  static const Color pastelIndigo = Color(0xFFEFF0FE);
  static const Color pastelIndigoInk = primaryIndigo;

  static const Color pastelMint = Color(0xFFECFDF5);
  static const Color pastelMintInk = Color(0xFF059669);

  // ---------------------------------------------------------------------------
  // Restrained Gradients
  // ---------------------------------------------------------------------------

  /// Primary indigo brand gradient used sparingly on hero elements and highlights.
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[primaryIndigo, gradientEnd],
  );

  /// Rich electric sky-to-royal-blue-to-indigo gradient for featured hero cards.
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[electricSky, royalBlue, primaryIndigo],
  );

  /// Soft editorial gradient from crisp white to subtle surface.
  static const LinearGradient subtleSurfaceGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[surface, subtleSurface],
  );
}
