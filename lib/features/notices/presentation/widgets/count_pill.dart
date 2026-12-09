import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/app_tokens.dart';
import '../utils/relative_time.dart';

/// The unread count bubble, used next to the title and on the Unread chip.
class CountPill extends StatelessWidget {
  const CountPill({super.key, required this.count, this.inverted = false});

  final int count;

  /// Use light-on-dark colours when the pill sits on a selected chip.
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final locale = context.locale.languageCode;
    return Semantics(
      label: LocaleKeys.notices_unreadCount.tr(
        args: [formatNumber(count, locale)],
      ),
      excludeSemantics: true,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 150),
        child: Container(
          key: ValueKey(count),
          constraints: const BoxConstraints(minWidth: 20),
          padding: EdgeInsets.symmetric(
            horizontal: spacing.xs + spacing.xxs,
            vertical: spacing.xxs,
          ),
          decoration: BoxDecoration(
            color: inverted ? colors.onPrimary : colors.primary,
            borderRadius: BorderRadius.circular(spacing.radiusLg),
          ),
          child: Text(
            formatNumber(count, locale),
            textAlign: TextAlign.center,
            style: context.textStyles.labelSmall?.copyWith(
              color: inverted ? colors.primary : colors.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
