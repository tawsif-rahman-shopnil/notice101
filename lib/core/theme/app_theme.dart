import 'package:flutter/material.dart';

import 'app_tokens.dart';

/// Brand palette from the brief.
abstract final class BrandColors {
  static const cyan = Color(0xFF0891B2);
  static const mist = Color(0xFFE6F6FA);
  static const ink = Color(0xFF0F2530);
  static const coral = Color(0xFFE5484D);
  static const amber = Color(0xFFF5A524);
}

abstract final class AppTheme {
  static const _spacing = AppSpacing();

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: BrandColors.cyan).copyWith(
      primary: BrandColors.cyan,
      onPrimary: Colors.white,
      primaryContainer: BrandColors.mist,
      onPrimaryContainer: BrandColors.ink,
      surface: Colors.white,
      onSurface: BrandColors.ink,
      onSurfaceVariant: const Color(0xFF52666F),
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: const Color(0xFFF7FAFB),
      outline: const Color(0xFF9AAAB2),
      outlineVariant: const Color(0xFFDCE4E8),
      error: BrandColors.coral,
      onError: Colors.white,
      inverseSurface: BrandColors.ink,
      onInverseSurface: Colors.white,
    );
    return _build(
      scheme,
      const NoticeColors(
        unreadAccent: BrandColors.cyan,
        unreadSurface: Color(0xFFF5FBFD),
        readContentOpacity: 0.55,
        iconTile: BrandColors.mist,
        onIconTile: BrandColors.ink,
        skeleton: Color(0xFFDDE3EC),
        errorTint: Color(0xFFFBE4E1),
        snackbarAction: BrandColors.amber,
      ),
    );
  }

  static ThemeData dark() {
    const surface = Color(0xFF0B1A21);
    final scheme =
        ColorScheme.fromSeed(
          seedColor: BrandColors.cyan,
          brightness: Brightness.dark,
        ).copyWith(
          primary: const Color(0xFF3CC3E0),
          onPrimary: BrandColors.ink,
          primaryContainer: const Color(0xFF0E3B48),
          onPrimaryContainer: BrandColors.mist,
          surface: surface,
          onSurface: const Color(0xFFE3EEF2),
          onSurfaceVariant: const Color(0xFF9DB1BA),
          surfaceContainerLowest: const Color(0xFF08141A),
          surfaceContainerLow: const Color(0xFF112630),
          outline: const Color(0xFF5B707A),
          outlineVariant: const Color(0xFF213942),
          error: const Color(0xFFFF6B6F),
          onError: BrandColors.ink,
          inverseSurface: const Color(0xFFE3EEF2),
          onInverseSurface: BrandColors.ink,
        );
    return _build(
      scheme,
      const NoticeColors(
        unreadAccent: Color(0xFF3CC3E0),
        unreadSurface: Color(0xFF0F2731),
        readContentOpacity: 0.5,
        iconTile: Color(0xFF14323D),
        onIconTile: BrandColors.mist,
        skeleton: Color(0xFF1C313A),
        errorTint: Color(0xFF3A1D21),
        snackbarAction: Color(0xFFB86E00),
      ),
    );
  }

  static ThemeData _build(ColorScheme scheme, NoticeColors noticeColors) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      visualDensity: VisualDensity.standard,
    );
    final text = base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    final chipShape = StadiumBorder(
      side: BorderSide(color: scheme.outline.withValues(alpha: 0.6)),
    );

    return base.copyWith(
      textTheme: text,
      extensions: [_spacing, noticeColors],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      chipTheme: ChipThemeData(
        shape: chipShape,
        showCheckmark: false,
        backgroundColor: scheme.surface,
        selectedColor: scheme.primary,
        labelStyle: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
        secondaryLabelStyle: text.labelLarge?.copyWith(
          color: scheme.onPrimary,
          fontWeight: FontWeight.w600,
        ),
        padding: EdgeInsets.symmetric(horizontal: _spacing.xs),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_spacing.radiusMd),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: noticeColors.snackbarAction,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_spacing.radiusSm),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: const StadiumBorder(),
          padding: EdgeInsets.symmetric(
            horizontal: _spacing.xl,
            vertical: _spacing.sm,
          ),
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: scheme.primary,
        textColor: scheme.onPrimary,
      ),
    );
  }
}
