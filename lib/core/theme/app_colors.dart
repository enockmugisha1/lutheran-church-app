import 'package:flutter/material.dart';

/// Single source of truth for all SpiritHub colors.
///
/// Dark mode uses the "warm midnight" palette (cool blue with maroon warmth).
/// Never reference raw hex literals elsewhere — always use these constants.
abstract final class AppColors {
  // ── Dark backgrounds ────────────────────────────────────────────────────────
  static const surface         = Color(0xFF0D0A14); // warm midnight — app bg
  static const surfaceElevated = Color(0xFF17131F); // slightly lighter sections
  static const card            = Color(0xFF1A1620); // card / bottom sheet bg
  static const cardHover       = Color(0xFF232030); // pressed / hover state

  // ── Light backgrounds ───────────────────────────────────────────────────────
  static const surfaceLight    = Color(0xFFFAF7F2); // warm off-white
  static const cardLight       = Color(0xFFFFFFFF);
  static const cardHoverLight  = Color(0xFFF3EFE9);

  // ── Accent ──────────────────────────────────────────────────────────────────
  static const accent          = Color(0xFFC9A961); // candle gold — all interactive elements
  static const accentMuted     = Color(0xFF8B7038); // gold pressed state
  static const accentLight     = Color(0xFFE8C76A); // gold highlight / shimmer

  // ── Semantic ────────────────────────────────────────────────────────────────
  /// Liturgical-season hero gradient — ONLY for Liturgiya hero cards
  static const liturgyBlue     = Color(0xFF2D5F8B);
  static const liturgyBlue2    = Color(0xFF1A3D5C);

  static const success         = Color(0xFF4A8B6F); // read indicators
  static const error           = Color(0xFFCF6679);

  // ── Brand legacy (kept for liturgical color mapping) ────────────────────────
  static const maroon          = Color(0xFF4A1028);
  static const maroon2         = Color(0xFF6B1A38);

  // ── Text ────────────────────────────────────────────────────────────────────
  static const textPrimary     = Color(0xFFF5F1E8); // parchment cream
  static const textSecondary   = Color(0xFFB4B0A4); // muted descriptions
  static const textTertiary    = Color(0xFF888780); // timestamps, micro labels

  static const textPrimaryLight   = Color(0xFF1A1A1A);
  static const textSecondaryLight = Color(0xFF5A5760);
  static const textTertiaryLight  = Color(0xFF9E9A94);

  // ── Dividers ────────────────────────────────────────────────────────────────
  static const divider      = Color(0x14F5F1E8); // rgba(245,241,232, 0.08)
  static const dividerLight = Color(0xFFEEEBE7);

  // ── Gradients ───────────────────────────────────────────────────────────────
  static const goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentLight, accent, accentMuted],
  );

  static const maroonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [maroon2, maroon, Color(0xFF2C0818)],
  );

  static const liturgyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [liturgyBlue, liturgyBlue2],
  );

  static const hymnOfDayGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accent, accentMuted],
  );

  // ── Spacing ─────────────────────────────────────────────────────────────────
  static const double xs  = 4;
  static const double sm  = 8;
  static const double md  = 12;
  static const double lg  = 16;
  static const double xl  = 24;
  static const double xxl = 32;

  // ── Radii ───────────────────────────────────────────────────────────────────
  static const double radiusSm   = 8;
  static const double radiusMd   = 12;
  static const double radiusLg   = 16;
  static const double radiusXl   = 20;
  static const double radiusPill = 999;
}
