import 'package:flutter/material.dart';

/// Spacing and radius scale. Widgets read these through `context.spacing`
/// instead of hard-coding numbers, so the rhythm stays consistent.
@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    this.xxs = 2,
    this.xs = 4,
    this.sm = 8,
    this.md = 12,
    this.lg = 16,
    this.xl = 24,
    this.xxl = 32,
    this.radiusSm = 8,
    this.radiusMd = 12,
    this.radiusLg = 16,
    this.iconTile = 40,
  });

  final double xxs;
  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;
  final double radiusSm;
  final double radiusMd;
  final double radiusLg;

  /// Size of the square tile that holds a notice's category icon.
  final double iconTile;

  @override
  AppSpacing copyWith() => this;

  @override
  AppSpacing lerp(AppSpacing? other, double t) => this;
}

/// Colours that have a meaning in the notice board and are not part of the
/// Material [ColorScheme].
@immutable
class NoticeColors extends ThemeExtension<NoticeColors> {
  const NoticeColors({
    required this.unreadAccent,
    required this.unreadSurface,
    required this.readContentOpacity,
    required this.iconTile,
    required this.onIconTile,
    required this.skeleton,
    required this.errorTint,
    required this.snackbarAction,
  });

  /// Left bar and "New" label on unread cards.
  final Color unreadAccent;

  /// Very light wash behind unread cards.
  final Color unreadSurface;

  /// How much read cards fade back.
  final double readContentOpacity;

  final Color iconTile;
  final Color onIconTile;
  final Color skeleton;

  /// Soft background behind the error illustration.
  final Color errorTint;

  /// Action colour on the dark snackbar (the "RETRY" in the wireframe).
  final Color snackbarAction;

  @override
  NoticeColors copyWith({
    Color? unreadAccent,
    Color? unreadSurface,
    double? readContentOpacity,
    Color? iconTile,
    Color? onIconTile,
    Color? skeleton,
    Color? errorTint,
    Color? snackbarAction,
  }) {
    return NoticeColors(
      unreadAccent: unreadAccent ?? this.unreadAccent,
      unreadSurface: unreadSurface ?? this.unreadSurface,
      readContentOpacity: readContentOpacity ?? this.readContentOpacity,
      iconTile: iconTile ?? this.iconTile,
      onIconTile: onIconTile ?? this.onIconTile,
      skeleton: skeleton ?? this.skeleton,
      errorTint: errorTint ?? this.errorTint,
      snackbarAction: snackbarAction ?? this.snackbarAction,
    );
  }

  @override
  NoticeColors lerp(NoticeColors? other, double t) {
    if (other == null) return this;
    return NoticeColors(
      unreadAccent: Color.lerp(unreadAccent, other.unreadAccent, t)!,
      unreadSurface: Color.lerp(unreadSurface, other.unreadSurface, t)!,
      readContentOpacity:
          readContentOpacity +
          (other.readContentOpacity - readContentOpacity) * t,
      iconTile: Color.lerp(iconTile, other.iconTile, t)!,
      onIconTile: Color.lerp(onIconTile, other.onIconTile, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      errorTint: Color.lerp(errorTint, other.errorTint, t)!,
      snackbarAction: Color.lerp(snackbarAction, other.snackbarAction, t)!,
    );
  }
}

extension ThemeTokens on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textStyles => Theme.of(this).textTheme;
  AppSpacing get spacing =>
      Theme.of(this).extension<AppSpacing>() ?? const AppSpacing();
  NoticeColors get noticeColors => Theme.of(this).extension<NoticeColors>()!;
}
