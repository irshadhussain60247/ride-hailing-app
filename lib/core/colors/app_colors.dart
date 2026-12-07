import 'package:flutter/material.dart';

/// Curated color tokens for RideFlow (Light & Dark, Brand, Semantic Status).
abstract final class AppColors {
  // Brand & Accent
  static const Color primary = Color(0xFF111827);
  static const Color primaryAccent = Color(0xFF2563EB);
  static const Color secondary = Color(0xFF10B981);
  static const Color tertiary = Color(0xFFF59E0B);

  // Light Surfaces & Backgrounds
  static const Color appBackground = Color(0x54B9CAEF); // #B9CAEF54
  static const Color scaffoldLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceVariantLight = Color(0xFFF1F5F9);
  static const Color borderLight = Color(0xFFE2E8F0);

  // Dark Surfaces & Backgrounds
  static const Color scaffoldDark = Color(0xFF0B1120);
  static const Color surfaceDark = Color(0xFF111827);
  static const Color surfaceVariantDark = Color(0xFF1E293B);
  static const Color borderDark = Color(0xFF334155);

  // Text Colors
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);
  static const Color textMutedLight = Color(0xFF94A3B8);

  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFFCBD5E1);
  static const Color textMutedDark = Color(0xFF64748B);

  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color successSoft = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFEF4444);
  static const Color errorSoft = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoSoft = Color(0xFFDBEAFE);

  // Map & Ride Specific
  static const Color pickupPin = Color(0xFF10B981);
  static const Color destinationPin = Color(0xFFEF4444);
  static const Color routeLine = Color(0xFF2563EB);
  static const Color mapRoad = Color(0xFFFFFFFF);
  static const Color mapRoadDark = Color(0xFF1E293B);
  static const Color mapBlock = Color(0xFFE2E8F0);
  static const Color mapBlockDark = Color(0xFF0F172A);
  static const Color mapPark = Color(0xFFD1FAE5);
  static const Color mapWater = Color(0xFFDBEAFE);
}
