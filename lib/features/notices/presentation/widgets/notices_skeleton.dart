import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/skeleton.dart';

/// Placeholder rows shown while the first load is in flight.
class NoticesSkeleton extends StatelessWidget {
  const NoticesSkeleton({super.key, this.rows = 5});

  final int rows;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Semantics(
      label: LocaleKeys.notices_loading.tr(),
      liveRegion: true,
      child: ExcludeSemantics(
        child: SkeletonPulse(
          child: ListView.separated(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.all(spacing.lg),
            itemCount: rows,
            separatorBuilder: (_, _) => SizedBox(height: spacing.md),
            itemBuilder: (context, _) => Row(
              children: [
                SkeletonBox(
                  width: spacing.iconTile + spacing.xs,
                  height: spacing.iconTile + spacing.xs,
                  radius: spacing.radiusMd,
                ),
                SizedBox(width: spacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SkeletonBox(height: 12),
                      SizedBox(height: spacing.sm),
                      const FractionallySizedBox(
                        widthFactor: 0.55,
                        child: SkeletonBox(height: 10),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
